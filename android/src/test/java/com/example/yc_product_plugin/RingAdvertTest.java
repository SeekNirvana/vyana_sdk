package com.example.yc_product_plugin;

import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import org.junit.Test;

public class RingAdvertTest {
    @Test
    public void keepsAdvertsWithTheSdkProductCodes() {
        // Manufacturer data 0x7810, as ByteUtil.byteToString writes it.
        assertTrue(YcProductPluginDevice.isRingAdvert("0201060303E0FF05FF107801AB"));
        assertTrue(YcProductPluginDevice.isRingAdvert("0AFFC5FE0102"));
    }

    @Test
    public void dropsOtherAdverts() {
        assertFalse(YcProductPluginDevice.isRingAdvert("0201061AFF4C000215"));
        assertFalse(YcProductPluginDevice.isRingAdvert(""));
        assertFalse(YcProductPluginDevice.isRingAdvert(null));
    }
}
