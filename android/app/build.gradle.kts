plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val fitaiJvmTarget = providers.gradleProperty("fitai.jvmTarget").get()

android {
    sourceSets.getByName("main").java.srcDir("../shared/src/main/kotlin")
    namespace = "com.fitai.fitai"
    compileSdk = providers.gradleProperty("fitai.compileSdk").get().toInt()
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.toVersion(fitaiJvmTarget)
        targetCompatibility = JavaVersion.toVersion(fitaiJvmTarget)
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        val visualTest = providers.gradleProperty("target").orNull?.contains("integration_test/uikit/") == true
        applicationId = if (visualTest) "com.fitai.fitai.visualtest" else "com.fitai.fitai"
        manifestPlaceholders["fitaiAppLabel"] = if (visualTest) "WELAIQ UIKit" else "WELAIQ"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = providers.gradleProperty("fitai.mobileMinSdk").get().toInt()
        targetSdk = providers.gradleProperty("fitai.targetSdk").get().toInt()
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.fromTarget(fitaiJvmTarget)
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("com.google.android.gms:play-services-wearable:20.0.1")
}
