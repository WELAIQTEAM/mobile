plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("org.jetbrains.kotlin.plugin.compose")
}

val fitaiJvmTarget = providers.gradleProperty("fitai.jvmTarget").get()

android {
    sourceSets.getByName("main").java.srcDir("../shared/src/main/kotlin")
    namespace = "com.fitai.fitai.wear"
    compileSdk = providers.gradleProperty("fitai.compileSdk").get().toInt()

    defaultConfig {
        applicationId = "com.fitai.fitai"
        minSdk = providers.gradleProperty("fitai.wearMinSdk").get().toInt()
        targetSdk = providers.gradleProperty("fitai.targetSdk").get().toInt()
        versionCode = 1
        versionName = "1.0"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.toVersion(fitaiJvmTarget)
        targetCompatibility = JavaVersion.toVersion(fitaiJvmTarget)
    }
    buildFeatures { compose = true }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.fromTarget(fitaiJvmTarget)
    }
}

dependencies {
    implementation("com.google.android.gms:play-services-wearable:20.0.1")
    implementation(platform("androidx.compose:compose-bom:2025.12.01"))
    implementation("androidx.activity:activity-compose:1.12.2")
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.ui:ui-tooling-preview")
    debugImplementation("androidx.compose.ui:ui-tooling")
    implementation("androidx.compose.foundation:foundation")
    implementation("androidx.wear.compose:compose-material:1.5.6")
    implementation("androidx.wear.compose:compose-navigation:1.5.6")
    implementation("androidx.lifecycle:lifecycle-runtime-compose:2.9.4")
    implementation("androidx.lifecycle:lifecycle-viewmodel-ktx:2.9.4")
    implementation("io.insert-koin:koin-androidx-compose:4.1.1")
    implementation("com.caverock:androidsvg-aar:1.4")
}
