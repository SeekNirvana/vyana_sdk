# Read by name in RingSdkInternals.java.
-keepclassmembers class com.jy.ring.JyRingClient {
    com.jy.ring.RingCapabilities cachedCapabilities;
    java.util.LinkedHashMap scanned;
    com.jy.ring.internal.JyRingClientCore core;
}
-keepclassmembers class com.jy.ring.internal.JyRingClientCore {
    com.jy.ring.internal.RingCommandTransport transport;
}
