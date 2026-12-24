# Add project specific ProGuard rules here.
# You can control the set of applied configuration files using the
# proguardFiles setting in build.gradle.
#
# For more details, see
#   http://developer.android.com/guide/developing/tools/proguard.html

# If your project uses WebView with JS, uncomment the following
# and specify the fully qualified class name to the JavaScript interface
# class:
#-keepclassmembers class fqcn.of.javascript.interface.for.webview {
#   public *;
#}

# Uncomment this to preserve the line number information for
# debugging stack traces.
#-keepattributes SourceFile,LineNumberTable

# If you keep the line number information, uncomment this to
# hide the original source file name.
#-renamesourcefileattribute SourceFile


# Obfuscation compression level, 0 to 7. The default is 5 and is normally left alone
-optimizationpasses 5
# Do not mix upper and lower case; obfuscated class names are lower case
-dontusemixedcaseclassnames
# Do not skip non-public library classes
-dontskipnonpubliclibraryclasses
# Do not skip members of non-public library classes
-dontskipnonpubliclibraryclassmembers
# No preverification. Preverify is one of ProGuard's four steps; Android does not need it, and skipping it makes obfuscation faster.
-dontpreverify
# Write a mapping file when the project is obfuscated
# It maps each class name to its obfuscated name
# Then use printmapping to name the mapping file
-verbose
-printmapping priguardMapping.txt
# The algorithms used for obfuscation; the argument is a filter
# This filter is the one Google recommends and is normally left alone
-optimizations !code/simplification/artithmetic,!field/*,!class/merging/*
# Keep annotations
-keepattributes *Annotation*,InnerClasses
# Keep generics
-keepattributes Signature
# Keep annotations, inner classes, generics and anonymous classes
-keepattributes *Annotation*,InnerClasses,Signature,EnclosingMethod
# Rename the source file shown in stack traces
-renamesourcefileattribute SourceFile
# Keep line numbers in stack traces
-keepattributes SourceFile,LineNumberTable

#############################################
#
# Common parts that Android development needs to keep (leave alone unless there is a special need)
#
#############################################

################The four Android components and a custom Application###############
# Keep the four Android components, custom Application classes and so on
# because these subclasses may all be called from outside
-keep public class * extends android.app.Activity
-keep public class * extends android.app.Appliction
-keep public class * extends android.app.Service
-keep public class * extends android.content.BroadcastReceiver
-keep public class * extends android.content.ContentProvider
-keep public class * extends android.app.backup.BackupAgentHelper
-keep public class * extends android.preference.Preference
-keep public class * extends android.view.View
-keep public class com.android.vending.licensing.ILicensingService

################common###############
#-keep public class * implements com.jess.arms.integration.ConfigModule
#Keep WanApplication
#-keep class com.zying.wanandroid.app.WanApplication
#Keep the database classes
#-keep class com.zying.wanandroid.mvp.model.greendao.** { *; }
#Keep the entity classes
#-keep class com.zying.wanandroid.mvp.model.entity.** { *; }
#Keep custom views
#-keep class com.zying.wanandroid.mvp.ui.widget.** { *; }
# Keep Parcelable classes
-keep class * implements android.os.Parcelable {
  public static final android.os.Parcelable$Creator *;
}
# Keep Serializable classes
-keepnames class * implements java.io.Serializable
# Keep generics
# This matters for mapping JSON to entities
-keepattributes Signature
# Keep the resources under R
-keep class **.R$* {*;}
# Suppress warnings
-ignorewarnings
-keepclassmembers class **.R$* {#All static fields in R that hold resource ids
    public static <fields>;
}
-keepclasseswithmembernames class * { # Keep native methods
    native <methods>;
}
# Keep onXXEvent and **On*Listener callbacks
-keepclassmembers class * {
    void *(**On*Event);
    void *(**On*Listener);
}
-keepclassmembers enum * {  # For enum types, keep the two methods below: enums are special, and both are called through reflection,
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

################support###############
-keep class android.support.** { *; }
-keep interface android.support.** { *; }
-dontwarn android.support.**

################androidx packages###############
-keep class com.google.android.material.** {*;}
-keep class androidx.** {*;}
-keep public class * extends androidx.**
-keep interface androidx.** {*;}
-dontwarn com.google.android.material.**
-dontnote com.google.android.material.**
-dontwarn androidx.**

################butterknife###############
-keep class butterknife.** { *; }
-dontwarn butterknife.internal.**
-keep class **$$ViewBinder { *; }
-keepclasseswithmembernames class * {
   @butterknife.* <fields>;
}
-keepclasseswithmembernames class * {
 @butterknife.* <methods>;
}

################gson###############
-keepattributes Signature
-keepattributes *Annotation*
-keep class sun.misc.Unsafe { *; }
-keep class com.google.gson.stream.** { *; }
# Application classes that will be serialized/deserialized over Gson
-keep class com.sunloto.shandong.bean.** { *; }

################EventBus###############
-keepattributes *Annotation*
-keepclassmembers class * {
    @org.greenrobot.eventbus.Subscribe <methods>;
}
-keep enum org.greenrobot.eventbus.ThreadMode { *; }

# And if you use AsyncExecutor:
-keepclassmembers class * extends org.greenrobot.eventbus.util.ThrowableFailureEvent {
    <init>(java.lang.Throwable);
}

################BaseRecyclerViewAdapterHelper#################
-keep class com.chad.library.adapter.base.**{*;}
-dontwarn com.chad.library.adapter.base.**

################LikeButton#################
-keep class com.like.** {*;}
-dontwarn com.like.**

################FlycoDialog#################
-keep class com.flyco.dialog.** {*;}
-dontwarn com.flyco.dialog.**
-keep class com.flyco.animation.** {*;}
-dontwarn com.flyco.animation.**
-keep class com.nineoldandroids.** {*;}
-dontwarn com.nineoldandroids.**

################CalendarView#################
-keepclasseswithmembers class * {
    public <init>(android.content.Context);
}

################GreenDao#################
-keepclassmembers class * extends org.greenrobot.greendao.AbstractDao {
public static java.lang.String TABLENAME;
}
-keep class **$Properties { *; }
# If you DO use SQLCipher:
-keep class org.greenrobot.greendao.database.SqlCipherEncryptedHelper { *; }
# If you do NOT use SQLCipher:
-dontwarn net.sqlcipher.database.**
# If you do NOT use RxJava:
-dontwarn rx.**