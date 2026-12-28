import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The AdMob application id. Empty until this app has its own AdMob record:
// with an empty id the manifest carries no usable publisher and AdConfig
// reports isConfigured false, so the SDK is never initialised and the app runs
// with ads off. A build never falls back to Google's test publisher and never
// borrows another app's id.
// AdMob application id for the manifest placeholder. The real id arrives from CI
// (ADMOB_APP_ID_ANDROID); Google's test publisher is the fallback so the SDK can
// initialise at all.
//
// This used to resolve to an empty string when no real id was supplied, and an
// empty id does not mean "no ads": the Ads SDK throws inside
// MobileAdsInitProvider while the process starts, so a build with no AdMob app
// record installed, opened and closed - the same symptom as the R8 launch crash,
// from a different cause. An optional SDK whose configuration is missing must
// degrade to no ads, never to a dead process. The Dart side still refuses to
// request an ad unless the unit ids are real, so a build that falls back here
// shows nothing and earns nothing, and a real id restores ads with no other
// change.
val admobRealId: String? =
    (System.getenv("ADMOB_APP_ID_ANDROID")
        ?: (project.findProperty("ADMOB_APP_ID_ANDROID") as String?))
        ?.trim()
        ?.takeIf { it.startsWith("ca-app-pub-") && !it.startsWith("ca-app-pub-3940256099942544") }
val admobAppId: String = admobRealId ?: "ca-app-pub-3940256099942544~3347511713"

if (admobRealId == null) {
    val admobMessage = listOf(
        "==============================================================",
        "ADMOB: this build has no real AdMob application id.",
        "  The SDK initialises against Google's test publisher so the",
        "  process can start; no ad is requested and nothing is earned.",
        "  Set ADMOB_APP_ID_ANDROID to this app's app id from AdMob.",
        "  Pass -PrequireAdmobAppId=true to make this a build failure.",
        "==============================================================",
    ).joinToString("\n")
    if ((project.findProperty("requireAdmobAppId") as String?) == "true") {
        throw GradleException(admobMessage)
    }
    logger.warn(admobMessage)
} else {
    logger.lifecycle("ADMOB: application id $admobAppId")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

android {
    namespace = "com.roidnet.visualschedule"
    compileSdk = maxOf(36, flutter.compileSdkVersion)
    ndkVersion = flutter.ndkVersion

    lint {
        checkReleaseBuilds = false
    }


    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.roidnet.visualschedule"
        manifestPlaceholders["admobAppId"] = admobAppId
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = maxOf(24, flutter.minSdkVersion) // Unity mediation requires API 24+
        targetSdk = maxOf(36, flutter.targetSdkVersion)
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Release key comes from CI secrets only; falls back to debug signing for test builds.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
