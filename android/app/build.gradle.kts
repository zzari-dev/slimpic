import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Google Services plugin for Firebase
    id("com.google.gms.google-services")
}

android {
    namespace = "co.zzari.slimpic"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "co.zzari.slimpic"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            val keystorePropertiesFile = rootProject.file("key.properties")
            if (keystorePropertiesFile.exists()) {
                val keystoreProperties = Properties()
                try {
                    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
                    val storeFileValue = keystoreProperties["storeFile"] as String
                    
                    // 환경변수가 설정되지 않은 경우 체크
                    if (storeFileValue.contains("\${KEYSTORE_FILE}")) {
                        println("Warning: Environment variables not set. Using debug signing.")
                        return@create
                    }
                    
                    keyAlias = keystoreProperties["keyAlias"] as String
                    keyPassword = keystoreProperties["keyPassword"] as String
                    storeFile = file(storeFileValue)
                    storePassword = keystoreProperties["storePassword"] as String
                } catch (e: Exception) {
                    println("Error loading keystore properties: ${e.message}. Using debug signing.")
                    return@create
                }
            } else {
                println("Warning: key.properties file not found. Using debug signing.")
            }
        }
    }

    buildTypes {
        release {
            // 키스토어가 제대로 설정된 경우만 release signing 사용
            val releaseSigningConfig = signingConfigs.findByName("release")
            if (releaseSigningConfig?.storeFile?.exists() == true) {
                signingConfig = releaseSigningConfig
            } else {
                println("Using debug signing for release build")
                signingConfig = signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
        debug {
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}
