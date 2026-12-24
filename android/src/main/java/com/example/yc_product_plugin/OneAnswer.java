package com.example.yc_product_plugin;

import java.util.concurrent.atomic.AtomicBoolean;

/** Passes on the first answer and ignores the rest; a method channel result may be used only once. */
final class OneAnswer {

    interface Receiver {
        void receive(boolean value);
    }

    private final AtomicBoolean given = new AtomicBoolean();
    private final Receiver receiver;

    OneAnswer(Receiver receiver) {
        this.receiver = receiver;
    }

    void give(boolean value) {
        if (given.compareAndSet(false, true)) receiver.receive(value);
    }
}
