import java.util.Properties
import java.io.FileInputStream

// Load keystore properties for signed release
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    // Added for Firebase Cloud Messaging
    id("com.google.gms.google-services")
}

val localProperties = Properties()
val localPropertiesFile = rootProject.file("local.properties")
if (localPropertiesFile.exists()) {
    localProperties.load(FileInputStream(localPropertiesFile))
}

val flutterVersionCode = localProperties.getProperty("flutter.versionCode")
val flutterVersionName = localProperties.getProperty("flutter.versionName")

android {
    namespace = "com.kiitquest" // Updated from your previous configuration
    compileSdk = 36
    ndkVersion = "27.0.12077973"

    signingConfigs {
        create("release") {
            // Safer way to get properties in Kotlin DSL
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storePassword = keystoreProperties.getProperty("storePassword")
            
            val path = keystoreProperties.getProperty("storeFile")
            if (path != null) {
                storeFile = file(path)
            }
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "11"
    }

    defaultConfig {
        applicationId = "com.kiitquest"
        minSdk = 24
        targetSdk = 36
        versionCode = flutterVersionCode?.toInt() ?: 1
        versionName = flutterVersionName ?: "1.0"
    }

    buildTypes {
        getByName("release") {
            // Link to the signing config above
            signingConfig = signingConfigs.getByName("release")
            
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

dependencies {
    implementation("androidx.appcompat:appcompat:1.7.0")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}

configurations.all {
    resolutionStrategy {
        force("androidx.appcompat:appcompat:1.7.0")
    }
}

flutter {
    source = "../.."
}

// import java.util.Properties
// import java.io.FileInputStream

// val keystoreProperties = Properties()
// val keystorePropertiesFile = rootProject.file("key.properties")
// if (keystorePropertiesFile.exists()) {
//     keystoreProperties.load(FileInputStream(keystorePropertiesFile))
// }

// plugins {
//     id("com.android.application")
//     id("kotlin-android")
//     id("dev.flutter.flutter-gradle-plugin")
// }

// android {
//     namespace = "com.kiitquest"
//     compileSdk = 36
//     ndkVersion = "27.0.12077973"

//     signingConfigs {
//         create("release") {
//             keyAlias = keystoreProperties["keyAlias"] as String?
//             keyPassword = keystoreProperties["keyPassword"] as String?
//             storeFile = keystoreProperties["storeFile"]?.let { file(it) }
//             storePassword = keystoreProperties["storePassword"] as String?
//         }
//     }

//     compileOptions {
//         sourceCompatibility = JavaVersion.VERSION_11
//         targetCompatibility = JavaVersion.VERSION_11
//     }

//     kotlinOptions {
//         jvmTarget = "11"
//     }

//     defaultConfig {
//         applicationId = "com.kiitquest"
//         minSdk = 24
//         targetSdk = 36
//         versionCode = 1
//         versionName = "1.0"
//     }

//     buildTypes {
//         getByName("release") {
//             // This links the signing config correctly in Kotlin
//             signingConfig = signingConfigs.getByName("release")
            
//             isMinifyEnabled = false
//             isShrinkResources = false
//         }
//     }
// }

// flutter {
//     source = "../.."
// }



// // plugins {
// //     id("com.android.application")
// //     id("kotlin-android")
// //     // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
// //     id("dev.flutter.flutter-gradle-plugin")
// // }

// // android {
// //     namespace = "com.example.kiit_quest"
// //     compileSdk = 36
// //     ndkVersion = "27.0.12077973"

// //     compileOptions {
// //         sourceCompatibility = JavaVersion.VERSION_11
// //         targetCompatibility = JavaVersion.VERSION_11
// //     }

// //     kotlinOptions {
// //         jvmTarget = JavaVersion.VERSION_11.toString()
// //     }

// //     defaultConfig {
// //         // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
// //         applicationId = "com.example.kiit_quest"
// //         // You can update the following values to match your application needs.
// //         // For more information, see: https://flutter.dev/to/review-gradle-config.
// //         minSdk = 24
// //         targetSdk = 36
// //         versionCode = 1
// //         versionName = "1.0"
// //     }

// //     buildTypes {
// //         release {
// //             // TODO: Add your own signing config for the release build.
// //             // Signing with the debug keys for now, so `flutter run --release` works.
// //             signingConfig = signingConfigs.getByName("debug")
// //         }
// //     }
// // }

// // flutter {
// //     source = "../.."
// // }
