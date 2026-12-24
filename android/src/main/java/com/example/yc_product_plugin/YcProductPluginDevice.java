package com.example.yc_product_plugin;

import android.Manifest;
import android.annotation.SuppressLint;
import android.app.Activity;
import android.app.Application;
import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.le.BluetoothLeScanner;
import android.bluetooth.le.ScanCallback;
import android.bluetooth.le.ScanRecord;
import android.bluetooth.le.ScanResult;
import android.bluetooth.le.ScanSettings;
import android.content.Context;
import android.content.pm.PackageManager;
import android.graphics.Color;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.provider.CalendarContract;
import android.text.TextUtils;
import android.util.Log;
import android.view.View;
import android.widget.Toast;

import androidx.annotation.NonNull;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;

import com.iflytek.cloud.ErrorCode;
import com.iflytek.cloud.InitListener;
import com.iflytek.cloud.RecognizerListener;
import com.iflytek.cloud.RecognizerResult;
import com.iflytek.cloud.SpeechConstant;
import com.iflytek.cloud.SpeechError;
import com.iflytek.cloud.SpeechRecognizer;

import com.wevey.selector.dialog.DialogInterface;
import com.wevey.selector.dialog.MDAlertDialog;
import com.yucheng.ycbtsdk.Constants;
import com.yucheng.ycbtsdk.YCBTClient;
import com.yucheng.ycbtsdk.bean.ScanDeviceBean;
import com.yucheng.ycbtsdk.response.BleConnectResponse;
import com.yucheng.ycbtsdk.response.BleDataResponse;
import com.yucheng.ycbtsdk.response.BleScanListResponse;
import com.yucheng.ycbtsdk.response.BleScanResponse;
import com.yucheng.ycbtsdk.utils.ByteUtil;

import org.json.JSONException;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;

import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;

public class YcProductPluginDevice {

    static boolean isNeedReplay = true;

    static ArrayList<Map<String, Object>> list = new ArrayList<Map<String, Object>>();


    static ArrayList<Map<String, BluetoothDevice>> deviceList = new ArrayList<Map<String, BluetoothDevice>>();

    private static SpeechRecognizer mIat;

    private static HashMap<String, String> mIatResults = new LinkedHashMap<>();

    private Toast mToast;


    private static int ret = 0;

    private static InitListener mInitListener = new InitListener() {

        @Override
        public void onInit(int code) {
            Log.d("test onInit", "SpeechRecognizer init() code = " + code);
            if (code != ErrorCode.SUCCESS) {
                Log.d("test onInit","Initialization failed, error code: " + code);
            }
        }
    };

    /**
     * Connect a device
     *
     * @param arguments
     * @param result
     */
    public static void connectDevice(Object arguments, @NonNull MethodChannel.Result result) {

        Log.d("MARK-", "Connecting to the device, Android connectDevice : ");
        stopNamelessRingScan();
        isNeedReplay = true;
        String macAddress = (String) arguments;
        BluetoothDevice device = null;
        for (int i = 0; i < deviceList.size(); i++) {
            if (deviceList.get(i).containsKey(macAddress)) {
                device = deviceList.get(i).get(macAddress);
            }
//            if(deviceList.get(i).get("macAddress")!=null) {
//                if (deviceList.get(i).get("macAddress").equals(macAddress)) {
//                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.ECLAIR) {
//                       device=(BluetoothDevice)deviceList.get(i).get("device");
//                    }
//                    break;
//                }
//            }
        }
        if (device != null) {
            YCBTClient.connectBleDevice(device, new BleConnectResponse() {
                @Override
                public void onConnectResponse(int i) {

                    if (isNeedReplay == false) {
                        return;
                    }

                    Log.d("MARK-", "Device connection onConnectResponse: " + i);

                    isNeedReplay = false;
                    result.success(0 == i ||
                            YCBTClient.connectState() == Constants.BLEState.ReadWriteOK);
                }
            });
        } else {
            result.success(false);
        }
    }

    // The SDK gives one connect attempt 10 s and may retry; past this, answer and
    // let the caller fall back to a scan.
    private static final long RECONNECT_TIMEOUT_MS = 15000;

    /**
     * Reconnects to a saved ring by its MAC address, without a scan.
     * Answers exactly once: true when that ring is connected, false otherwise.
     *
     * YCBTClient.reconnectDevice is not used: it starts a scan of its own and may
     * answer more than once or not at all. This is the SDK's own auto-reconnect
     * path instead (BluetoothAdapter.getRemoteDevice, then connectBleDevice).
     */
    public static void reconnectDevice(Context context, Object arguments, @NonNull MethodChannel.Result result) {
        final Handler main = new Handler(Looper.getMainLooper());
        final OneAnswer answer = new OneAnswer(value -> main.post(() -> result.success(value)));

        final String mac = arguments instanceof String
                ? ((String) arguments).trim().toUpperCase(Locale.ROOT) : "";
        BluetoothAdapter adapter = BluetoothAdapter.getDefaultAdapter();
        if (!BluetoothAdapter.checkBluetoothAddress(mac) || adapter == null
                || !hasPermission(context) || !adapter.isEnabled()) {
            answer.give(false);
            return;
        }
        if (isConnectedTo(mac)) {
            answer.give(true);
            return;
        }

        stopNamelessRingScan();
        BluetoothDevice device = null;
        for (Map<String, BluetoothDevice> scanned : deviceList) {
            if (scanned.containsKey(mac)) device = scanned.get(mac);
        }
        try {
            if (device == null) device = adapter.getRemoteDevice(mac);
            main.postDelayed(() -> answer.give(isConnectedTo(mac)), RECONNECT_TIMEOUT_MS);
            // false means the SDK did not start and will not call back: another
            // ring is connected or connecting, or a permission is missing.
            boolean started = YCBTClient.connectBleDevice(device,
                    code -> answer.give(0 == code || isConnectedTo(mac)));
            if (!started) answer.give(isConnectedTo(mac));
        } catch (RuntimeException e) { // a permission revoked meanwhile, or an SDK failure
            Log.d("LHY", "reconnectDevice failed: " + e);
            answer.give(false);
        }
    }

    private static boolean isConnectedTo(String mac) {
        return YCBTClient.connectState() == Constants.BLEState.ReadWriteOK
                && mac.equalsIgnoreCase(YCBTClient.getBindDeviceMac());
    }

    /**
     * Disconnect the device
     *
     * @param arguments
     * @param result
     */
    public static void disConnectDevice(Object arguments, @NonNull MethodChannel.Result result) {
        String macAddress = (String) arguments;
        YCBTClient.disconnectBle();
        result.success(true);
    }


    /**
     * Stop scanning
     *
     * @param result
     */
    public static void stopScanDevice(@NonNull MethodChannel.Result result) {

        YCBTClient.stopScanBle();
        stopNamelessRingScan();
        result.success(null);
    }

    /**
     * Scan for devices
     *
     * @param result
     */
    public static void scanDevice(Context context, Object arguments, @NonNull MethodChannel.Result result) {


        if (!hasPermission(context)) {
            // Answer instead of leaving the Dart future waiting forever.
            result.success(new ArrayList<Map<String, Object>>());
            return;
        }
        YCBTClient.stopScanBle();
        int time = (int) arguments; // In seconds

        list.clear();
        deviceList.clear();
        final ScanCallback thisNamelessScan = startNamelessRingScan();

//        YCBTClient.startScanBle(new BleScanResponse() {
//            @Override
//            public void onScanResponse(int i, ScanDeviceBean scanDeviceBean) {
//                Log.d("LHY", "Devices found: onScanResponse");
//                if (scanDeviceBean != null) {
//
//                    Log.d("LHY", "Device found: " + scanDeviceBean.getDeviceName() + ", " +
//                            scanDeviceBean.getDeviceMac() + "," + scanDeviceBean.getDeviceRssi());
//
//                    Map<String, Object> deviceInfo =
//                            new HashMap<String, Object>();
//                    if(TextUtils.isEmpty(scanDeviceBean.getDeviceName())){
//                        String name = SharedPrefesHelper.getSharedPreferences(context,"flutter").getString(scanDeviceBean.getDeviceMac(),"");
//                        deviceInfo.put("name", name);
//                    }else{
//                        deviceInfo.put("name", scanDeviceBean.getDeviceName());
//                        SharedPrefesHelper.getSharedPreferences(context,"flutter").edit().putString(scanDeviceBean.getDeviceMac(),scanDeviceBean.getDeviceName());
//                    }
//
//                    deviceInfo.put("macAddress", scanDeviceBean.getDeviceMac());
//                    deviceInfo.put("deviceIdentifier", scanDeviceBean.getDeviceMac());
//                    deviceInfo.put("rssiValue", scanDeviceBean.getDeviceRssi());
//
//                    deviceInfo.put("deviceColor", scanDeviceBean.ringColor);
//                    deviceInfo.put("deviceIndex", scanDeviceBean.ringNumber);
//                    deviceInfo.put("imageIndex", scanDeviceBean.imageId);
//
//                    boolean isHasDevice = false;
//                     for (int j = 0; j < list.size(); j++) {
//                         if (scanDeviceBean.getDeviceMac().equals(list.get(j).get("macAddress"))) {
////                             isHasDevice = true;
////                             break;
//                             list.remove(j);
//                             j--;
//                         }
//                     }
//                //    if (!isHasDevice) {
//                        list.add(deviceInfo);
//                  //  }
//
//                } else {
//                    Log.d("LHY", "Device found: null");
//                }
//            }
//        }, time);

        int productId = 0x7810;

        int timeOut = time;
        YCBTClient.startScanBle( new BleScanResponse() {
            @Override
            public void onScanResponse(int code, ScanDeviceBean scanDeviceBean) {

                Log.d("LHY", "Devices found: onScanResponse");
                if (scanDeviceBean != null) {

                    Log.d("LHY", "Device found: " + scanDeviceBean.getDeviceName() + ", " +
                            scanDeviceBean.getDeviceMac() + "," + scanDeviceBean.getDeviceRssi());

                    Map<String, Object> deviceInfo =
                            new HashMap<String, Object>();
                    if (TextUtils.isEmpty(scanDeviceBean.getDeviceName())) {
                        deviceInfo.put("name", scanDeviceBean.getDeviceMac());
                    } else {
                        deviceInfo.put("name", scanDeviceBean.getDeviceName());
                    }

                    deviceInfo.put("macAddress", scanDeviceBean.getDeviceMac());
                    deviceInfo.put("deviceIdentifier", scanDeviceBean.getDeviceMac());
                    deviceInfo.put("rssiValue", scanDeviceBean.getDeviceRssi());

                    deviceInfo.put("deviceColor", scanDeviceBean.ringColor);
                    deviceInfo.put("deviceIndex", scanDeviceBean.ringNumber);
                    deviceInfo.put("imageIndex", scanDeviceBean.imageId);


                    Map<String, BluetoothDevice> deviceInfo2 =
                            new HashMap<String, BluetoothDevice>();
                    deviceInfo2.put(scanDeviceBean.getDeviceMac(), scanDeviceBean.device);

                    for (int j = 0; j < list.size(); j++) {
                        if (scanDeviceBean.getDeviceMac().equals(list.get(j).get("macAddress"))) {
//                             isHasDevice = true;
//                             break;
                            list.remove(j);
                            j--;
                        }
                    }
                    for (int j = 0; j < deviceList.size(); j++) {
                        if (deviceList.get(j).containsKey(scanDeviceBean.getDeviceMac())) {
                            deviceList.remove(j);
                            j--;
                        }
                    }
                    //    if (!isHasDevice) {
                    list.add(deviceInfo);
                    deviceList.add(deviceInfo2);
                    //  }

                } else {
                    Log.d("LHY", "Device found: null");
                }
            }

            @NonNull
            private List<ScanDeviceBean> getScanDeviceBeanList(List<ScanDeviceBean> scanBean, String etText) {
                String lowerCase = etText.toLowerCase();
                List<ScanDeviceBean> scanBeanTemp = new ArrayList<>();
                for (int i = 0; i < scanBean.size(); i++) {
                    ScanDeviceBean scanDeviceBean1 = scanBean.get(i);
                    if (scanDeviceBean1.getDeviceName().toLowerCase().contains(lowerCase)) {
                        scanBeanTemp.add(scanDeviceBean1);
                    }
                }
                return scanBeanTemp;
            }
        }, timeOut, 0);//0x7810

        // Timed task
        new Handler().postDelayed(new Runnable() {
            @Override
            public void run() {
                // A newer scanDevice may have started its own scan; leave that one running.
                if (namelessRingScan == thisNamelessScan) stopNamelessRingScan();
                result.success(list);
            }
        }, time * 1000);
    }

    // The ring SDK's scanner drops any device whose name the phone has not
    // cached yet (BluetoothDevice.getName() empty). Some Android phones never
    // cache a ring's name before the first connection, so the ring is never
    // listed. This second scan keeps those rings, with the SDK's own
    // advertisement check and the name the ring advertises.
    // shortcut: two scan starts per scanDevice; Android throttles an app past
    // 5 starts in 30 s, so a third rescan inside 30 s can come back empty.
    // Once a ring confirms this scan, drop the SDK's and keep only this one.
    private static ScanCallback namelessRingScan;

    // Same product codes the SDK's BleHelper.filterDevice looks for in the
    // advertisement, as its upper-case hex string (ByteUtil.byteToString).
    static boolean isRingAdvert(String advertHex) {
        if (advertHex == null) return false;
        return advertHex.contains("1078") || advertHex.contains("1178")
                || advertHex.contains("1278") || advertHex.contains("1378")
                || advertHex.contains("C5FE");
    }

    // The app declares the Bluetooth permissions and scanDevice checks them (hasPermission);
    // a revoked one is caught in these three methods.
    @SuppressLint("MissingPermission")
    private static ScanCallback startNamelessRingScan() {
        stopNamelessRingScan();
        BluetoothAdapter adapter = BluetoothAdapter.getDefaultAdapter();
        if (adapter == null || !adapter.isEnabled()) return null;
        BluetoothLeScanner scanner = adapter.getBluetoothLeScanner();
        if (scanner == null) return null;
        ScanCallback callback = new ScanCallback() {
            @Override
            public void onScanResult(int callbackType, ScanResult scanResult) {
                addNamelessRing(scanResult);
            }

            @Override
            public void onBatchScanResults(List<ScanResult> results) {
                for (ScanResult scanResult : results) addNamelessRing(scanResult);
            }

            @Override
            public void onScanFailed(int errorCode) {
                Log.d("LHY", "nameless ring scan failed: " + errorCode);
            }
        };
        try {
            scanner.startScan(null, new ScanSettings.Builder()
                    .setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY).build(), callback);
            namelessRingScan = callback;
        } catch (SecurityException | IllegalStateException e) { // no permission, or Bluetooth turned off
            Log.d("LHY", "nameless ring scan not started: " + e);
        }
        return namelessRingScan;
    }

    @SuppressLint("MissingPermission")
    private static void stopNamelessRingScan() {
        ScanCallback callback = namelessRingScan;
        namelessRingScan = null;
        if (callback == null) return;
        BluetoothAdapter adapter = BluetoothAdapter.getDefaultAdapter();
        BluetoothLeScanner scanner = adapter == null ? null : adapter.getBluetoothLeScanner();
        if (scanner == null) return;
        try {
            scanner.stopScan(callback);
        } catch (SecurityException | IllegalStateException e) {
            Log.d("LHY", "nameless ring scan not stopped: " + e);
        }
    }

    // Runs on the main thread (scan callbacks are posted there), like the SDK's.
    @SuppressLint("MissingPermission")
    private static void addNamelessRing(ScanResult scanResult) {
        BluetoothDevice device = scanResult.getDevice();
        ScanRecord record = scanResult.getScanRecord();
        if (device == null || record == null) return;
        String mac = device.getAddress();
        for (Map<String, Object> known : list) {
            if (mac.equals(known.get("macAddress"))) return; // the SDK (or we) already listed it
        }
        if (!isRingAdvert(ByteUtil.byteToString(record.getBytes()))) return;

        String name = record.getDeviceName();
        if (TextUtils.isEmpty(name)) {
            try {
                name = device.getName();
            } catch (SecurityException ignored) {
            }
        }
        Log.d("LHY", "nameless ring scan kept: " + mac + " name " + name);

        Map<String, Object> deviceInfo = new HashMap<String, Object>();
        deviceInfo.put("name", TextUtils.isEmpty(name) ? mac : name);
        deviceInfo.put("macAddress", mac);
        deviceInfo.put("deviceIdentifier", mac);
        deviceInfo.put("rssiValue", scanResult.getRssi());
        list.add(deviceInfo);
        deviceList.add(Collections.singletonMap(mac, device));
    }


    /**
     * Listen for Bluetooth state changes
     */
    public static void setupDeviceStateObserver(
            Handler handler,
            EventChannel.EventSink eventSink) {

        YCBTClient.registerBleStateChange(code -> {
            int state = setupBlutetoothState(code);
            Log.d("LHY", "setupDeviceStateObserver: Bluetooth state " + state);

            Map map = new HashMap();
            map.put(YcProductPluginFlutterType.NativeEventType.bluetoothStateChange, state);

            // What to do for DFU?
            if (code == Constants.BLEState.ReadWriteOK) {

                Map<String, Object> deviceInfo =
                        new HashMap<String, Object>();

                deviceInfo.put("name", YCBTClient.getBindDeviceName());
                deviceInfo.put("macAddress", YCBTClient.getBindDeviceMac());
                deviceInfo.put("deviceIdentifier", YCBTClient.getBindDeviceMac());
                deviceInfo.put("rssiValue", 0);

                map.put(YcProductPluginFlutterType.NativeEventType.deviceInfo, deviceInfo);
            }

            handler.post(new Runnable() {
                @Override
                public void run() {
                    eventSink.success(map);
                }
            });


        });
    }

    public static boolean hasPermission(Context context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            if (ContextCompat.checkSelfPermission(context, Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED
                    || ContextCompat.checkSelfPermission(context, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {

                return false;
            }
        }
        return true;
    }

    /**
     * Get the current state
     *
     * @param result
     */
    public static void getBluetoothState(@NonNull MethodChannel.Result result) {
        int state = setupBlutetoothState(YCBTClient.connectState());
        result.success(state);
    }

    /**
     * Shut down
     */

    public static void shutdown(@NonNull MethodChannel.Result result) {
        YCBTClient.appShutDown(1, new BleDataResponse() {
            @Override
            public void onDataResponse(int i, float v, HashMap hashMap) {

            }
        });
        result.success(0);
    }

    /**
     * Map the Bluetooth state
     *
     * @param getState
     * @return
     */
    private static int setupBlutetoothState(int getState) {

        int state =
                YcProductPluginFlutterType.BluetoothState.off;

        if (getState == Constants.BLEState.ReadWriteOK) {
            state = YcProductPluginFlutterType.BluetoothState.connected;
        } else if (getState == Constants.BLEState.TimeOut) {
            state = YcProductPluginFlutterType.BluetoothState.connectFailed;
        } else if (getState == Constants.BLEState.Disconnect) {
            state = YcProductPluginFlutterType.BluetoothState.disconnected;
        } else if (getState == Constants.BLEState.NotOpen) {
            state = YcProductPluginFlutterType.BluetoothState.off;
        } else {
            state = YcProductPluginFlutterType.BluetoothState.on;
        }

        return state;
    }

    public static void startListening(ActivityPluginBinding activityPluginBinding,Context context,@NonNull MethodChannel.Result result) {
        if (ContextCompat.checkSelfPermission(context, Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            // Request permissions
            ActivityCompat.requestPermissions(activityPluginBinding.getActivity(), new String[]{Manifest.permission.RECORD_AUDIO}, 1);
        } else {
            setParam(context);
            ret = mIat.startListening(new RecognizerListener() {

                @Override
                public void onBeginOfSpeech() {

                }

                @Override
                public void onError(SpeechError error) {
                    Log.d("test", "onError " + error.getPlainDescription(true));
                }

                @Override
                public void onEndOfSpeech() {

                }

                @Override
                public void onResult(RecognizerResult results, boolean isLast) {
                    Log.d("test", results.getResultString());
                    if (isLast) {
                        Log.d("test", "onResult finished");
                    }
                  //  result.success(results.getResultString());
                     printResult(results,result);
                }

                @Override
                public void onVolumeChanged(int volume, byte[] data) {

                }

                @Override
                public void onEvent(int eventType, int arg1, int arg2, Bundle obj) {

                }
            });
            Log.d("test", ret + "");
        }
    }


    /**
     * Show the result
     */
    private static void printResult(RecognizerResult results,@NonNull MethodChannel.Result result) {
        String text = JsonParser.parseIatResult(results.getResultString());
        String sn = null;
        // Read the sn field of the JSON result
        try {
            JSONObject resultJson = new JSONObject(results.getResultString());
            sn = resultJson.optString("sn");
        } catch (JSONException e) {
            e.printStackTrace();
        }

        mIatResults.put(sn, text);

        StringBuffer resultBuffer = new StringBuffer();
        for (String key : mIatResults.keySet()) {
            resultBuffer.append(mIatResults.get(key));
        }
        HashMap map = new HashMap();
        map.put("code", YcProductPluginFlutterType.PluginState.succeed);
        map.put("data", resultBuffer.toString());
        result.success(map);
    }


    /**
     * Listener for the dictation UI
     */
//    private val mRecognizerDialogListener: RecognizerDialogListener =
//        object : RecognizerDialogListener {
//
//            override fun onResult(p0: RecognizerResult?, p1: Boolean) {
//
//            }
//
//            override fun onError(error: SpeechError) {
//                showTip(error.getPlainDescription(true))
//            }
//        }

    /**
     * Parameters
     *
     * @return
     */
    public static void setParam(Context context) {
        mIat = SpeechRecognizer.createRecognizer(context, mInitListener);
        // Clear the parameters
        mIat.setParameter(SpeechConstant.PARAMS, null);
        // Set the dictation engine
        mIat.setParameter(SpeechConstant.ENGINE_TYPE, SpeechConstant.TYPE_CLOUD);
        // Set the result format
        mIat.setParameter(SpeechConstant.RESULT_TYPE, "json");

        mIat.setParameter(SpeechConstant.LANGUAGE, "zh_cn");
        mIat.setParameter(SpeechConstant.ACCENT, "mandarin");

        // Do not show error codes in the dialog
        //mIat.setParameter("view_tips_plain","false");

        // Start-of-speech timeout: how long the user may stay silent before it counts as a timeout
        mIat.setParameter(SpeechConstant.VAD_BOS, "4000");

        // End-of-speech timeout: how long after the user stops speaking the input counts as finished and recording stops by itself
        mIat.setParameter(SpeechConstant.VAD_EOS, "1000");

        // Punctuation: "0" returns results without punctuation, "1" with punctuation
        mIat.setParameter(SpeechConstant.ASR_PTT, "1");
    }


}
