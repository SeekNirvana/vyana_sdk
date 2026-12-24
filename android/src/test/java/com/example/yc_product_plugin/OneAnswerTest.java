package com.example.yc_product_plugin;

import static org.junit.Assert.assertEquals;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import org.junit.Test;

public class OneAnswerTest {
    @Test
    public void onlyTheFirstAnswerIsPassedOn() {
        List<Boolean> received = new ArrayList<>();
        OneAnswer answer = new OneAnswer(received::add);
        answer.give(true);
        answer.give(false);
        answer.give(true);
        assertEquals(Collections.singletonList(true), received);
    }
}
