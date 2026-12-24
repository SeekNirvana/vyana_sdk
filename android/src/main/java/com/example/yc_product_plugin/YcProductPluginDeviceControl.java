package com.example.yc_product_plugin;

import android.os.Handler;
import android.util.Log;

import androidx.annotation.NonNull;

import com.yucheng.ycbtsdk.Constants;
import com.yucheng.ycbtsdk.YCBTClient;
import com.yucheng.ycbtsdk.response.BleDataResponse;
import com.yucheng.ycbtsdk.response.BleDeviceToAppDataResponse;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;

import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodChannel;

public class YcProductPluginDeviceControl {

    /**
     * Listen for device actions
     *
     * @param handler
     * @param eventSink
     */
    public static void setupDeviceControlObserver(
            Handler handler,
            EventChannel.EventSink eventSink) {


        YCBTClient.deviceToApp(new BleDeviceToAppDataResponse() {
            @Override
            public void onDataResponse(int i, HashMap hashMap) {

                Log.e("deviceToApp", "onDataResponse: " + hashMap);

                if (hashMap != null) {

                    if (0 == i) {
                        int dataType = (int) hashMap.get("dataType");
                        switch (dataType) {
                            case Constants.DATATYPE.DeviceTakePhoto:// Camera control

                                int photoCode = (int) hashMap.get("data");
                                HashMap photoMap = new HashMap();
                                photoMap.put(YcProductPluginFlutterType.NativeEventType.deviceControlPhotoStateChange, photoCode);

                                handler.post(new Runnable() {
                                    @Override
                                    public void run() {
                                        eventSink.success(photoMap);
                                    }
                                });

                                break;

                            case Constants.DATATYPE.DeviceFindMobile: // Find the phone
                                int findCode = (int) hashMap.get("data");
                                HashMap findMap = new HashMap();
                                findMap.put(YcProductPluginFlutterType.NativeEventType.deviceControlFindPhoneStateChange, findCode);

                                handler.post(new Runnable() {
                                    @Override
                                    public void run() {
                                        eventSink.success(findMap);
                                    }
                                });

                                break;

                            // Measurement state
                            case Constants.DATATYPE.DeviceMeasurementResult:
                                byte[] data = (byte[]) hashMap.get("datas");
                                int state = data[1];
                                int healthDataType = data[0];

                                HashMap stateInfo = new HashMap();
                                stateInfo.put("state", state);
                                stateInfo.put("healthDataType", healthDataType);

                                HashMap measureMap = new HashMap();
                                measureMap.put(
                                        YcProductPluginFlutterType.NativeEventType.deviceHealthDataMeasureStateChange,
                                        stateInfo
                                );

                                handler.post(new Runnable() {
                                    @Override
                                    public void run() {
                                        eventSink.success(measureMap);
                                    }
                                });
                                break;

                            // Sport state
                            case Constants.DATATYPE.DeviceSportModeControl:

                                byte[] datas = (byte[]) hashMap.get("datas");

                                int sportState = datas[0];
                                int sportType = datas[1];

                                HashMap sporttControlInfo = new HashMap();
                                sporttControlInfo.put("state", sportState);
                                sporttControlInfo.put("sportType", sportType);

                                HashMap sportMap = new HashMap();
                                sportMap.put(
                                        YcProductPluginFlutterType.NativeEventType.deviceSportStateChange,
                                        sporttControlInfo
                                );
                                handler.post(new Runnable() {
                                    @Override
                                    public void run() {
                                        eventSink.success(sportMap);
                                    }
                                });
                                break;

                            case Constants.DATATYPE.DeviceSwitchDial:

                                if (YCBTClient.getChipScheme() == Constants.Platform.JieLi) {

                                    String deviceName = hashMap.get("datas").toString();
                                    Log.d("WATCH", "onDataResponse: " + deviceName);

                                    if (deviceName.isEmpty() == false) {
                                        deviceName = deviceName.substring(1);
                                    }

                                    HashMap dialMap = new HashMap();
                                    dialMap.put(YcProductPluginFlutterType.NativeEventType.deviceJieLiWatchFaceChange, deviceName);
                                    handler.post(new Runnable() {
                                        @Override
                                        public void run() {
                                            eventSink.success(dialMap);
                                        }
                                    });

                                } else {

                                    byte[] ids = (byte[]) hashMap.get("datas");
                                    int dialID = (ids[0] & 0xff) + ((ids[1] & 0xff) << 8) + ((ids[2] & 0xff) << 16) + ((ids[3] & 0xff) << 24);

                                    HashMap dialMap = new HashMap();
                                    dialMap.put(YcProductPluginFlutterType.NativeEventType.deviceWatchFaceChange, dialID);
                                    handler.post(new Runnable() {
                                        @Override
                                        public void run() {
                                            eventSink.success(dialMap);
                                        }
                                    });
                                }

                                break;
                            case Constants.DATATYPE.DeviceEndECG:
                                Log.d("DeviceEndECG",hashMap.toString());

                                    HashMap hashMap1 = new HashMap();
                                    hashMap1.put(YcProductPluginFlutterType.NativeEventType.deviceEndECG, 0);

                                    handler.post(new Runnable() {
                                        @Override
                                        public void run() {
                                            eventSink.success(hashMap1);
                                        }
                                    });
                                break;

                            default:
                                break;
                        }
                    }
                }
            }
        });
    }

    /**
     * Control taking a photo
     *
     * @param arguments
     * @param result
     */
    public static void appControlTakePhoto(Object arguments, @NonNull MethodChannel.Result result) {

        Boolean isEnable = (Boolean) arguments;

        YCBTClient.appControlTakePhoto(isEnable ? 1 : 0, new BleDataResponse() {
            @Override
            public void onDataResponse(int i, float v, HashMap hashMap) {
                int state = YcProductPlugin.convertPluginState(i);
                HashMap map = new HashMap();
                map.put("code", state);
                map.put("data", "");
                result.success(map);
            }
        });
    }

    /**
     * Sport control
     *
     * @param arguments
     * @param result
     */
    public static void appControlSport(Object arguments, @NonNull MethodChannel.Result result) {

        ArrayList list = (ArrayList) arguments;

        if (list.size() < 2) {
            HashMap map = new HashMap();
            map.put("code", YcProductPluginFlutterType.PluginState.failed);
            map.put("data", "");
            result.success(map);
            return;
        }

        int state = (int) list.get(0);
        int sportType = (int) list.get(1);

        YCBTClient.appRunMode(state, sportType, new BleDataResponse() {
            @Override
            public void onDataResponse(int i, float v, HashMap hashMap) {
                int state = YcProductPlugin.convertPluginState(i);
                HashMap map = new HashMap();
                map.put("code", state);
                map.put("data", "");
                result.success(map);
            }
        });
    }


    /**
     * One-tap measurement
     *
     * @param arguments
     * @param result
     */
    public static void appControlMeasureHealthData(Object arguments, @NonNull MethodChannel.Result result) {

        ArrayList list = (ArrayList) arguments;

        if (list.size() < 2) {
            HashMap map = new HashMap();
            map.put("code", YcProductPluginFlutterType.PluginState.failed);
            map.put("data", "");
            result.success(map);
            return;
        }

        int state = (int) list.get(0);
        int dataType = (int) list.get(1);

        YCBTClient.appStartMeasurement(state, dataType, new BleDataResponse() {
            @Override
            public void onDataResponse(int i, float v, HashMap hashMap) {
                int state = YcProductPlugin.convertPluginState(i);
                HashMap map = new HashMap();
                map.put("code", state);
                map.put("data", "");
                result.success(map);
            }
        });

    }



    public static void realTimeDataUpload(Object arguments, @NonNull MethodChannel.Result result) {

        ArrayList list = (ArrayList) arguments;

        if (list.size() < 2) {
            HashMap map = new HashMap();
            map.put("code", YcProductPluginFlutterType.PluginState.failed);
            map.put("data", "");
            result.success(map);
            return;
        }

        boolean state = (boolean) list.get(0);
        int dataType = (int) list.get(1);

        // Flutter sends the DeviceRealTimeDataType enum index (0..7); the SDK's
        // appRealDataFromDevice expects a Constants.DATATYPE.Real_Upload* code
        // (1536+). Translate (passing through a raw SDK code if one is given).
        int sdkType = mapRealTimeDataType(dataType);

        YCBTClient.appRealDataFromDevice(state ? 1 : 0, sdkType, new BleDataResponse() {
            @Override
            public void onDataResponse(int i, float v, HashMap hashMap) {
                int state = YcProductPlugin.convertPluginState(i);
                HashMap map = new HashMap();
                map.put("code", state);
                map.put("data", "");
                result.success(map);
            }
        });
    }

    /// Maps DeviceRealTimeDataType (Flutter enum index) to the SDK realtime
    /// data-type constant expected by appRealDataFromDevice.
    private static int mapRealTimeDataType(int index) {
        switch (index) {
            case 0: // step
                return Constants.DATATYPE.Real_UploadSport;
            case 1: // heartRate
                return Constants.DATATYPE.Real_UploadHeart;
            case 2: // bloodOxygen
                return Constants.DATATYPE.Real_UploadBloodOxygen;
            case 3: // bloodPressure
                return Constants.DATATYPE.Real_UploadBlood;
            case 4: // hrv
                return Constants.DATATYPE.Real_UploadECGHrv;
            case 5: // respirationRate
                return Constants.DATATYPE.Real_UploadRespiratoryRate;
            case 6: // sportMode
                return Constants.DATATYPE.Real_UploadRun;
            case 7: // combinedData
                return Constants.DATATYPE.Real_UploadComprehensive;
            default:
                // Already an SDK Real_Upload* code, or unknown — pass through.
                return index >= Constants.DATATYPE.Real_UploadSport
                        ? index
                        : Constants.DATATYPE.Real_UploadHeart;
        }
    }



}
