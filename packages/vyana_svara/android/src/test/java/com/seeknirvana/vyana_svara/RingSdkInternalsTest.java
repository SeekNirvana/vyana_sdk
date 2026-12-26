package com.seeknirvana.vyana_svara;

import static org.junit.Assert.assertArrayEquals;
import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertSame;
import static org.junit.Assert.assertThrows;
import static org.junit.Assert.assertTrue;

import com.jy.ring.AutoMeasurementMetric;
import com.jy.ring.AutoMeasurementSchedule;
import com.jy.ring.CombinedHealthHistorySample;
import com.jy.ring.CurrentActivity;
import com.jy.ring.HealthEvent;
import com.jy.ring.HealthReading;
import com.jy.ring.JyRingClient;
import com.jy.ring.LiveMeasurementKind;
import com.jy.ring.RingCapabilities;
import com.jy.ring.RingDevice;
import com.jy.ring.RingErrorCode;
import com.jy.ring.RingException;
import com.jy.ring.internal.ClientConnectionPolicy;
import com.jy.ring.internal.DeviceIdentity;
import com.jy.ring.internal.HealthProtocol;
import com.jy.ring.internal.JyFrame;
import com.jy.ring.internal.JyRingClientCore;
import com.jy.ring.internal.RingCapabilityParser;
import com.jy.ring.internal.RingCommandTransport;
import java.lang.reflect.Field;
import java.util.ArrayList;
import java.util.List;
import java.util.TimeZone;
import kotlin.Unit;
import kotlin.coroutines.Continuation;
import kotlin.coroutines.EmptyCoroutineContext;
import kotlinx.coroutines.BuildersKt;
import kotlinx.coroutines.channels.BufferOverflow;
import kotlinx.coroutines.flow.Flow;
import kotlinx.coroutines.flow.FlowKt;
import kotlinx.coroutines.flow.MutableSharedFlow;
import kotlinx.coroutines.flow.SharedFlowKt;
import org.junit.Before;
import org.junit.Test;

/** Runs the ring SDK's own code against a pretend ring. */
public class RingSdkInternalsTest {
    private static final byte[] LISTED = {0x00, 0x01};

    private final PretendRing ring = new PretendRing();
    private final JyRingClientCore core = new JyRingClientCore(ring);
    private JyRingClient client;

    @Before
    public void connect() throws Exception {
        // Its constructor needs a phone; the fields do not.
        Field unsafe = Class.forName("sun.misc.Unsafe").getDeclaredField("theUnsafe");
        unsafe.setAccessible(true);
        client = (JyRingClient) unsafe.getType()
                .getMethod("allocateInstance", Class.class)
                .invoke(unsafe.get(null), JyRingClient.class);
        Field field = JyRingClient.class.getDeclaredField("core");
        field.setAccessible(true);
        field.set(client, core);
    }

    @Test
    public void withoutTheCorrectionARepeatedRequestEndsTheConnection() {
        ring.answer = new JyFrame(0x50, 1, 1, new byte[] {0});
        RingException error = assertThrows(RingException.class, () -> history(0));
        assertEquals(RingErrorCode.PROTOCOL_VIOLATION, error.getCode());
        assertTrue(ring.isInvalidated);
    }

    @Test
    public void aRingThatRepeatsTheRequestHasNotAnswered() throws Exception {
        RingSdkInternals.HistoryTransport watched = RingSdkInternals.watchHistory(client);
        for (int day = 0; day < 7; day++) {
            ring.answer = new JyFrame(0x50, 1, 1, new byte[] {(byte) day});
            assertEquals(0, history(day).size());
        }
        assertFalse(watched.hasAnswered());
        assertFalse(ring.isInvalidated);
        assertSame(watched, RingSdkInternals.watchHistory(client));
    }

    @Test
    public void aDayWithoutRecordsIsAnAnswer() throws Exception {
        RingSdkInternals.HistoryTransport watched = RingSdkInternals.watchHistory(client);
        ring.answer = new JyFrame(0x51, 1, 1, new byte[6]);
        assertEquals(0, history(0).size());
        assertTrue(watched.hasAnswered());
    }

    @Test
    public void recordsStillArrive() throws Exception {
        RingSdkInternals.HistoryTransport watched = RingSdkInternals.watchHistory(client);
        byte[] record = new byte[25];
        record[19] = 98; // blood oxygen
        ring.answer = new JyFrame(0x50, 1, 1, record);
        assertEquals(1, history(0).size());
        assertTrue(watched.hasAnswered());
        assertFalse(ring.isInvalidated);
    }

    @Test
    public void aBrokenAnswerIsStillAnError() throws Exception {
        RingSdkInternals.watchHistory(client);
        ring.answer = new JyFrame(0x50, 1, 1, new byte[] {1}); // another day
        assertThrows(RingException.class, () -> history(0));
        ring.answer = new JyFrame(0x50, 1, 1, new byte[24]);
        assertThrows(RingException.class, () -> history(0));
        ring.answer = new JyFrame(0x50, 2, 1, new byte[] {0});
        assertThrows(RingException.class, () -> history(0));
        assertTrue(ring.isInvalidated);
    }

    @Test
    public void theCorrectedListIsWhatTheSdkChecks() throws Exception {
        assertNull(RingSdkInternals.capabilities(client));
        RingCapabilities listed = RingCapabilityParser.INSTANCE.parse(LISTED);
        assertThrows(RingException.class, () -> start(listed, LiveMeasurementKind.HEART_RATE));
        assertEquals(0, ring.requests.size());

        RingCapabilities corrected = RingCapabilityParser.INSTANCE.parse(
                KnownRing.Companion.find(42458, 40961, 152, LISTED).correct(LISTED));
        RingSdkInternals.setCapabilities(client, corrected);
        RingCapabilities held = RingSdkInternals.capabilities(client);
        start(held, LiveMeasurementKind.HEART_RATE);
        start(held, LiveMeasurementKind.BLOOD_OXYGEN);
        assertEquals(2, ring.requests.size());
        assertThrows(RingException.class, () -> start(held, LiveMeasurementKind.STRESS));
        assertThrows(RingException.class, () -> start(held, LiveMeasurementKind.TEMPERATURE));
        assertEquals(2, ring.requests.size());
        assertFalse(held.getLongPressRingMicrophone());
    }

    @Test
    public void aScheduleForWhatDoesNotWorkCanBeSwitchedOff() throws Exception {
        KnownRing known = KnownRing.Companion.find(42458, 40961, 152, LISTED);
        AutoMeasurementSchedule off = new AutoMeasurementSchedule(0, 0, 23, 59, false, 30);
        ring.answer = new JyFrame(0x20, 1, 1, new byte[] {0, 0, 23, 59, 0, 30});
        RingCapabilities corrected = RingCapabilityParser.INSTANCE.parse(known.correct(LISTED));
        assertThrows(RingException.class,
                () -> run(done -> core.setAutoMeasurement(corrected, AutoMeasurementMetric.TEMPERATURE, off, done)));
        assertEquals(0, ring.requests.size());

        RingCapabilities allowed = RingCapabilityParser.INSTANCE.parse(
                known.correctAnd(RingFeature.TEMPERATURE, LISTED));
        run(done -> core.setAutoMeasurement(allowed, AutoMeasurementMetric.TEMPERATURE, off, done));
        assertEquals(1, ring.requests.size());
    }

    @Test
    public void theStepTotalNeedsTheHistoryFeature() throws Exception {
        KnownRing known = KnownRing.Companion.find(42458, 40961, 152, LISTED);
        assertTrue(known.getCountsSteps());
        ring.answer = new JyFrame(0x1d, 1, 1, new byte[] {
            0x5d, 0x33, 0x2d, 0x6b, 0, 0, 0x1e, 0, 0, 0, 0, 0, 0x17, 0
        });
        RingCapabilities corrected = RingCapabilityParser.INSTANCE.parse(known.correct(LISTED));
        assertThrows(RingException.class, () -> run(done -> core.readCurrentActivity(corrected, done)));
        assertThrows(RingException.class,
                () -> run(done -> core.readCombinedHistory(corrected, 0, 2_000, done)));

        RingCapabilities allowed = RingCapabilityParser.INSTANCE.parse(
                known.correctAnd(RingFeature.HISTORY, LISTED));
        CurrentActivity today = run(done -> core.readCurrentActivity(allowed, done));
        assertEquals(30, today.getSteps());
        assertEquals(23, today.getDistanceMeters());
        assertEquals(0, today.getCaloriesKcal());
    }

    // What the ring answers when asked who it is, with another address.
    private static final byte[] IDENTITY = {
        (byte) 0x98, 0, 0x11, 0x22, 0x33, 0x44, 0x0a, 0x1f, (byte) 0xda, (byte) 0xa5, 0x01, (byte) 0xa0
    };

    @Test
    public void theRingIsKnownByItsOwnAnswer() throws Exception {
        ring.answer = new JyFrame(0x25, 1, 1, IDENTITY);
        DeviceIdentity identity = run(core::readDeviceIdentity);
        assertNotNull(KnownRing.Companion.find(
                identity.getCustomerId(), identity.getProductId(), identity.getFirmwareVersion(), LISTED));
    }

    @Test
    public void aPairedRingIsAcceptedOnlyWithItsOwnAddress() throws Exception {
        ring.answer = new JyFrame(0x25, 1, 1, IDENTITY);
        DeviceIdentity identity = run(core::readDeviceIdentity);
        RingDevice paired = KnownRingsKt.pairedRing("AB123-0A1F", "11:22:33:44:0A:1F", false);
        RingDevice confirmed = ClientConnectionPolicy.INSTANCE.confirmCurrentIdentity(paired, identity);
        assertEquals(42458, confirmed.getCustomerId());
        assertEquals("11:22:33:44:0A:1F", confirmed.getProtocolMacAddress());

        RingDevice other = KnownRingsKt.pairedRing("AB123-0A1F", "66:22:33:44:0A:1F", false);
        assertThrows(RingException.class,
                () -> ClientConnectionPolicy.INSTANCE.confirmCurrentIdentity(other, identity));
    }

    @Test
    public void aReadingNobodyAskedForIsUnderstood() {
        byte[] payload = {(byte) 0xf3, 0x30, 0x2d, 0x6b, 0, 0, 98};
        HealthEvent reading = HealthProtocol.INSTANCE.parseEvent(
                new JyFrame(0x18, 1, 1, payload), TimeZone.getTimeZone("UTC"));
        HealthReading value = ((HealthEvent.Reading) reading).getValue();
        assertEquals(98, ((HealthReading.BloodOxygen) value).getPercent());
        HealthEvent finished = HealthProtocol.INSTANCE.parseEvent(
                new JyFrame(0x19, 1, 1, new byte[0]), TimeZone.getTimeZone("UTC"));
        assertEquals(LiveMeasurementKind.BLOOD_OXYGEN,
                ((HealthEvent.MeasurementFinished) finished).getKind());
    }

    @Test
    public void theLinkSendsAndReceivesAsTheSdkDoes() throws Exception {
        ring.answer = new JyFrame(0x2b, 1, 1, new byte[6]);
        RingLink link = RingSdkInternals.link(client);
        List<Integer> received = new ArrayList<>();
        BuildersKt.<Object>runBlocking(EmptyCoroutineContext.INSTANCE, (scope, done) -> {
            BuildersKt.launch(scope, EmptyCoroutineContext.INSTANCE,
                    kotlinx.coroutines.CoroutineStart.UNDISPATCHED,
                    (inner, next) -> FlowKt.first(link.getFrames(),
                            (frame, ignored) -> received.add(frame.getCommand()), (Continuation) next));
            return link.write(0x22, new byte[] {0}, (Continuation) done);
        });
        assertEquals(List.of(0x2b), received);
        assertArrayEquals(
                new byte[] {(byte) 0xfe, (byte) 0xfc, 0x22, 0, 1, 0, 1, 0, 1, 0, 0}, ring.requests.get(0));
    }

    @Test
    public void nothingHappensWithoutAConnection() throws Exception {
        Field field = JyRingClient.class.getDeclaredField("core");
        field.setAccessible(true);
        field.set(client, null);
        assertNull(RingSdkInternals.watchHistory(client));
    }

    private List<CombinedHealthHistorySample> history(int day) throws Exception {
        RingCapabilities all = RingCapabilityParser.INSTANCE.parse(new byte[] {(byte) 0xff, 0x01});
        return run(done -> core.readCombinedHistory(all, day, 2_000, done));
    }

    private void start(RingCapabilities can, LiveMeasurementKind kind) throws Exception {
        run(done -> core.startMeasurement(can, kind, done));
    }

    private interface Call {
        Object with(Continuation<Object> done);
    }

    @SuppressWarnings("unchecked")
    private static <T> T run(Call call) throws Exception {
        return (T) BuildersKt.runBlocking(
                EmptyCoroutineContext.INSTANCE,
                (scope, done) -> call.with((Continuation<Object>) (Continuation<?>) done));
    }

    private static final class PretendRing implements RingCommandTransport {
        final MutableSharedFlow<JyFrame> frames =
                SharedFlowKt.MutableSharedFlow(0, 8, BufferOverflow.SUSPEND);
        final List<byte[]> requests = new ArrayList<>();
        JyFrame answer;
        boolean isInvalidated;

        @Override
        public Flow<JyFrame> getFrames() {
            return frames;
        }

        @Override
        public int getEffectiveMtu() {
            return 247;
        }

        @Override
        public Object exchange(byte[] request, int command, Continuation<? super JyFrame> done) {
            requests.add(request);
            return answer;
        }

        @Override
        public Object writeWithResponse(byte[] request, Continuation<? super Unit> done) {
            requests.add(request);
            if (answer != null) frames.tryEmit(answer);
            return Unit.INSTANCE;
        }

        @Override
        public void invalidate(RingException error) {
            isInvalidated = true;
        }

        @Override
        public void close() {}
    }
}
