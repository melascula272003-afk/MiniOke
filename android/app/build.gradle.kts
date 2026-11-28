import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.minioke.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Application ID for Play Store
        applicationId = "com.minioke.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    signingConfigs {
        create("release") {
            // key.properties is generated from key.properties.example (never committed)
            val props = Properties()
            val keyPropsFile = file("../key.properties")
            if (keyPropsFile.exists()) {
                keyPropsFile.inputStream().use { props.load(it) }
                storeFile = file(props["storeFile"] as String)
                storePassword = props["storePassword"] as String
                keyAlias = props["keyAlias"] as String
                keyPassword = props["keyPassword"] as String
            } else {
                // Fallback for CI: read from environment variables
                val storeFile = System.getenv("KEYSTORE_PATH") ?: ""
                val storePassword = System.getenv("KEYSTORE_PASSWORD") ?: ""
                val keyAlias = System.getenv("KEY_ALIAS") ?: ""
                val keyPassword = System.getenv("KEY_PASSWORD") ?: ""
                if (storeFile.isNotBlank() && storePassword.isNotBlank() && keyAlias.isNotBlank() && keyPassword.isNotBlank()) {
                    this.storeFile = file(storeFile)
                    this.storePassword = storePassword
                    this.keyAlias = keyAlias
                    this.keyPassword = keyPassword
                }
                // Don't throw here - only throw when actually building release
            }
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Only configure signing if key.properties or env vars are available
            val keyPropsFile = file("../key.properties")
            val hasKeyProps = keyPropsFile.exists()
            val hasEnvVars = System.getenv("KEYSTORE_PATH") != null &&
                System.getenv("KEYSTORE_PASSWORD") != null &&
                System.getenv("KEY_ALIAS") != null &&
                System.getenv("KEY_PASSWORD") != null

            if (hasKeyProps || hasEnvVars) {
                signingConfig = signingConfigs.getByName("release")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        debug {
            // matchingFallbacks not needed for debug
        }
    }

    // Reduce APK size by removing unused resources
    packaging {
        resources {
            excludes.add("META-INF/*")
        }
    }

    // Build variants for different environments if needed
    // flavorDimensions "environment"
    // productFlavors {
    //     create("production") { dimension = "environment" }
    //     create("staging") { dimension = "environment" }
    // }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

// Enable Gradle configuration cache for faster builds
// (requires Gradle 8.5+ and compatible plugins)
// settings.gradle.kts should have: enableFeaturePreview("CONFIGURATION_CACHE")