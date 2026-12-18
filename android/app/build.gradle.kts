import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val uploadKeyProperties = Properties()
val uploadKeyPropertiesFile = rootProject.file("key.properties")
if (uploadKeyPropertiesFile.isFile) {
    uploadKeyPropertiesFile.inputStream().use(uploadKeyProperties::load)
}

android {
    namespace = "org.dhammaschoolfoundation.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "org.dhammaschoolfoundation.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            storeFile = uploadKeyProperties.getProperty("storeFile")?.let { rootProject.file(it) }
            storePassword = uploadKeyProperties.getProperty("storePassword")
            keyAlias = uploadKeyProperties.getProperty("keyAlias")
            keyPassword = uploadKeyProperties.getProperty("keyPassword")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

flutter {
    source = "../.."
}
