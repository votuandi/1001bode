import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// US-36: release signing with the upload key. Read from android/key.properties
// (ignored by git) or, on CI, from environment variables. Neither the
// keystore nor its passwords are ever committed; see docs/release/README.md.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) FileInputStream(file).use { load(it) }
}

fun signingValue(property: String, env: String): String? =
    keystoreProperties.getProperty(property) ?: System.getenv(env)

val uploadStoreFile = signingValue("storeFile", "BODE_UPLOAD_STORE_FILE")
val hasUploadKey = uploadStoreFile != null

android {
    namespace = "vn.bode1001.bode1001"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "vn.bode1001.bode1001"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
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
                storeFile = file(uploadStoreFile!!)
                storePassword = signingValue("storePassword", "BODE_UPLOAD_STORE_PASSWORD")
                keyAlias = signingValue("keyAlias", "BODE_UPLOAD_KEY_ALIAS")
                keyPassword = signingValue("keyPassword", "BODE_UPLOAD_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            // Without the upload key (CI checks, local `flutter run --release`)
            // the release build is signed with the debug key, which Google
            // Play rejects: such a build can never reach the store.
            signingConfig = if (hasUploadKey) {
                signingConfigs.getByName("upload")
            } else {
                logger.warn("US-36: no upload key (android/key.properties); release signed with the debug key")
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
