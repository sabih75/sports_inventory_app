pluginManagement {
    repositories {
        gradlePluginPortal()
        google()
        mavenCentral()
    }
    plugins {
        id("com.android.application") version "8.2.0" // ⚠ Match your Android Gradle Plugin version
        id("org.jetbrains.kotlin.android") version "1.9.0"
        id("com.google.gms.google-services") version "4.4.0" // Optional, if using Firebase
    }
}

rootProject.name = "sports_inventory_app"
include(":app")
