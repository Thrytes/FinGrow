plugins {
    id("com.android.application")

    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.fingrow.fingrow"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.fingrow.app"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            val keystoreFile = System.getenv("FINGROW_RELEASE_KEYSTORE") ?: project.findProperty("FINGROW_RELEASE_KEYSTORE") as String?
            val keystorePassword = System.getenv("FINGROW_KEYSTORE_PASSWORD") ?: project.findProperty("FINGROW_KEYSTORE_PASSWORD") as String?
            val keyAlias = System.getenv("FINGROW_KEY_ALIAS") ?: project.findProperty("FINGROW_KEY_ALIAS") as String?
            val keyPassword = System.getenv("FINGROW_KEY_PASSWORD") ?: project.findProperty("FINGROW_KEY_PASSWORD") as String?

            if (keystoreFile != null && keystorePassword != null && keyAlias != null && keyPassword != null) {
                storeFile = file(keystoreFile)
                storePassword = keystorePassword
                this.keyAlias = keyAlias
                this.keyPassword = keyPassword
            }
        }
    }

    buildTypes {
        release {
            val releaseConfig = signingConfigs.getByName("release")
            if (releaseConfig.storeFile != null) {
                signingConfig = releaseConfig
            } else {
                signingConfig = signingConfigs.getByName("debug")
            }
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("androidx.biometric:biometric:1.1.0")
}
