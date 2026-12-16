plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "ir.vintageradio.vintage_radio"
    compileSdk = flutter.compileSdkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // required by audio_service
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "ir.vintageradio.vintage_radio"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Debug-signed so the release APK installs out of the box.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    // Native libs are stripped via the llvm-strip toolchain during packaging.
    packaging {
        jniLibs {
            useLegacyPackaging = false
        }
    }
}

// Native-lib symbol-table extraction is not needed for a side-loaded APK;
// stripping is left enabled and handled by the stub llvm-strip toolchain.
afterEvaluate {
    tasks.matching { it.name.contains("NativeSymbolTables") }.configureEach {
        enabled = false
    }
}

dependencies {
    // required by audio_service (coreLibraryDesugaringEnabled)
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
