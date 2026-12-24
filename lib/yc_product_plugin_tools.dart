
import 'dart:ui';
import 'package:flutter/foundation.dart';


/// Helper class
class YcProductPluginTools {

   static void test() {
     debugPrint("Hello");
   }


   /// Convert an ordinary RGB color to RGB565
   static int colorToRGB565(Color color) {
     int red = (color.red >> 3) & 0x1F;
     int green = (color.green >> 2) & 0x3F;
     int blue = (color.blue >> 3) & 0x1F;

     return (red << 11) | (green << 5) | blue;
   }

}

