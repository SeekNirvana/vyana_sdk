package com.seeknirvana.vyana_svara;

import android.bluetooth.BluetoothDevice;
import com.jy.ring.JyRingClient;
import com.jy.ring.RingCapabilities;
import com.jy.ring.RingDevice;
import com.jy.ring.RingException;
import com.jy.ring.internal.AndroidScannedRing;
import com.jy.ring.internal.JyFrame;
import com.jy.ring.internal.JyFrameCodec;
import com.jy.ring.internal.JyRingClientCore;
import com.jy.ring.internal.RingCommandTransport;
import java.lang.reflect.Field;
import java.util.Map;
import kotlin.Unit;
import kotlin.coroutines.Continuation;
import kotlinx.coroutines.flow.Flow;

/**
 * Everything that reaches into the ring SDK where its public calls do not
 * suffice. Written for version 0.3.1: check each method when the AAR changes.
 *
 * <p>Java, because the types used are internal to the ring SDK's Kotlin. The
 * methods throw {@link ReflectiveOperationException} when a name is not there;
 * the caller then goes on without the correction.
 */
final class RingSdkInternals {
    private RingSdkInternals() {}

    /** What the SDK now lets the connected ring do; null until it has asked the ring. */
    static RingCapabilities capabilities(JyRingClient client) throws ReflectiveOperationException {
        return (RingCapabilities) field(JyRingClient.class, "cachedCapabilities").get(client);
    }

    /** Holds until the connection ends. */
    static void setCapabilities(JyRingClient client, RingCapabilities capabilities)
            throws ReflectiveOperationException {
        field(JyRingClient.class, "cachedCapabilities").set(client, capabilities);
    }

    /**
     * Lets the ring in system Bluetooth be connected to. Holds until the next
     * scan. The SDK checks what the device is when it connects.
     */
    static void addPaired(JyRingClient client, RingDevice ring, BluetoothDevice device)
            throws ReflectiveOperationException {
        @SuppressWarnings("unchecked")
        Map<String, AndroidScannedRing> scanned =
                (Map<String, AndroidScannedRing>) field(JyRingClient.class, "scanned").get(client);
        synchronized (scanned) { // the SDK's own lock
            if (!scanned.containsKey(ring.getId())) {
                scanned.put(ring.getId(), new AndroidScannedRing(ring, device));
            }
        }
    }

    /**
     * To be called before reading history. Holds until the connection ends.
     * Null without a connection, which the SDK reports itself.
     */
    static HistoryTransport watchHistory(JyRingClient client) throws ReflectiveOperationException {
        Object core = field(JyRingClient.class, "core").get(client);
        if (core == null) return null;
        Field transport = field(JyRingClientCore.class, "transport");
        RingCommandTransport current = (RingCommandTransport) transport.get(core);
        if (current instanceof HistoryTransport) return (HistoryTransport) current;
        HistoryTransport watched = new HistoryTransport(current);
        transport.set(core, watched);
        return watched;
    }

    /**
     * The SDK's connection, which sends one message at a time also when the SDK
     * itself is sending. Null without a connection.
     */
    static RingLink link(JyRingClient client) throws ReflectiveOperationException {
        Object core = field(JyRingClient.class, "core").get(client);
        if (core == null) return null;
        RingCommandTransport transport =
                (RingCommandTransport) field(JyRingClientCore.class, "transport").get(core);
        return new RingLink() {
            @Override
            public Flow<RingFrame> getFrames() {
                Flow<JyFrame> frames = transport.getFrames();
                return (collector, completion) -> frames.collect(
                        (frame, next) -> collector.emit(
                                new RingFrame(
                                        frame.getCommand(),
                                        frame.getTotalPackets(),
                                        frame.getPacketIndex(),
                                        frame.getPayload()),
                                next),
                        completion);
            }

            @Override
            public Object write(int command, byte[] payload, Continuation<? super Unit> completion) {
                return transport.writeWithResponse(
                        JyFrameCodec.INSTANCE.encode(command, payload, 1, 1), completion);
            }
        };
    }

    private static Field field(Class<?> type, String name) throws NoSuchFieldException {
        Field field = type.getDeclaredField(name);
        field.setAccessible(true);
        return field;
    }

    /**
     * Some rings send a command they do not know back unchanged. For history
     * that is one byte, the day asked for. The SDK takes it for a broken transfer
     * and disconnects, so it is given the message for a day without records.
     * Whether the ring has history at all is in {@link #hasAnswered}. All else
     * passes through unchanged.
     */
    static final class HistoryTransport implements RingCommandTransport {
        private static final int HISTORY = 0x50;
        private static final int NO_RECORDS = 0x51;

        private final RingCommandTransport transport;
        private volatile byte lastSent;
        private volatile boolean hasAnswered;

        HistoryTransport(RingCommandTransport transport) {
            this.transport = transport;
        }

        /** Whether any answer about history was more than the request sent back. */
        boolean hasAnswered() {
            return hasAnswered;
        }

        @Override
        public Flow<JyFrame> getFrames() {
            Flow<JyFrame> frames = transport.getFrames();
            return (collector, completion) ->
                    frames.collect((frame, next) -> collector.emit(translate(frame), next), completion);
        }

        private JyFrame translate(JyFrame frame) {
            int command = frame.getCommand();
            if (command != HISTORY && command != NO_RECORDS) return frame;
            byte[] payload = frame.getPayload();
            boolean isRequest = command == HISTORY
                    && frame.getTotalPackets() == 1
                    && payload.length == 1
                    && payload[0] == lastSent;
            if (!isRequest) {
                hasAnswered = true;
                return frame;
            }
            // Six bytes for the time, which the SDK does not use.
            return new JyFrame(NO_RECORDS, 1, 1, new byte[6]);
        }

        @Override
        public int getEffectiveMtu() {
            return transport.getEffectiveMtu();
        }

        @Override
        public Object exchange(byte[] request, int answer, Continuation<? super JyFrame> completion) {
            return transport.exchange(request, answer, completion);
        }

        @Override
        public Object writeWithResponse(byte[] request, Continuation<? super Unit> completion) {
            // A request for history ends with the day.
            if (request.length > 0) lastSent = request[request.length - 1];
            return transport.writeWithResponse(request, completion);
        }

        @Override
        public void invalidate(RingException error) {
            transport.invalidate(error);
        }

        @Override
        public void close() throws java.io.IOException {
            transport.close();
        }
    }
}
