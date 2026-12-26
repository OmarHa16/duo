import java.util.Properties

// Local-only settings such as MAPS_API_KEY. The file is git-ignored.
val localProperties = Properties().apply {
    val file = rootProject.file("local.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

// Upload-key settings for release bundles. android/key.properties is git-ignored.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
val hasUploadKey = keystoreProperties.getProperty("storeFile") != null

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Reads google-services.json for Firebase (android/app/google-services.json).
    id("com.google.gms.google-services")
}

android {
    namespace = "com.lovecoop.duo"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.lovecoop.duo"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // minSdk uses Flutter's default. The spec asks for 23, but the Flutter
        // build tool rewrites this line on every build. See README.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Launcher label.
        manifestPlaceholders["appLabel"] = "Duo"
        // Google Maps key from android/local.properties (MAPS_API_KEY). Empty
        // until set, so the map stays blank rather than using a placeholder key.
        manifestPlaceholders["mapsApiKey"] = localProperties.getProperty("MAPS_API_KEY", "")
        // AdMob app ID from ADMOB_APP_ID in local.properties. The default is the
        // public test app ID, so dev builds show test ads. Set the real ID before release.
        manifestPlaceholders["admobAppId"] = localProperties.getProperty(
            "ADMOB_APP_ID",
            "ca-app-pub-3940256099942544~3347511713",
        )
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasUploadKey) {
            create("upload") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        // Profile builds (DevTools testing) use the same key as release so the
        // Google sign-in SHA-1 registered in Firebase matches.
        // Flutter creates the profile build type after this script runs, so match it by name.
        all {
            if (name == "profile") {
                signingConfig = if (hasUploadKey) {
                    signingConfigs.getByName("upload")
                } else {
                    signingConfigs.getByName("debug")
                }
            }
        }
        release {
            // Keep WorkManager/Room generated classes that R8 would otherwise strip.
            isMinifyEnabled = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            // Release bundles use the upload key from android/key.properties. Without that
            // file (a fresh clone), fall back to the debug key so `flutter run --release` works.
            signingConfig = if (hasUploadKey) {
                signingConfigs.getByName("upload")
            } else {
                signingConfigs.getByName("debug")
            }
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
