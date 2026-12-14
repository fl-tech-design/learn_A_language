import java.util.Properties
import org.gradle.api.GradleException

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release-Signierung (Ticket #128): Die Zugangsdaten liegen in android/key.properties
// und werden nie im Repository gespeichert (siehe .gitignore).
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKeystore = keystorePropertiesFile.exists()
val keystoreProperties = Properties().apply {
    if (hasReleaseKeystore) {
        keystorePropertiesFile.inputStream().use { load(it) }
    }
}

// Liest einen Pflichtwert aus key.properties und bricht mit klarer Meldung ab,
// falls die Datei unvollständig ist.
fun releaseProperty(name: String): String =
    keystoreProperties.getProperty(name)?.takeIf { it.isNotBlank() }
        ?: throw GradleException("android/key.properties: Eintrag '$name' fehlt.")

android {
    namespace = "io.github.fltechdesign.learn_a_language"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Endgültige Application ID (Ticket #128, vom Projektinhaber freigegeben).
        // Nach einer Veröffentlichung nicht mehr änderbar.
        applicationId = "io.github.fltechdesign.learn_a_language"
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
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                storeFile = rootProject.file(releaseProperty("storeFile"))
                storePassword = releaseProperty("storePassword")
                keyAlias = releaseProperty("keyAlias")
                keyPassword = releaseProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Mit vorhandenem Release-Keystore echt signieren. Ohne key.properties
            // bleibt der Development-Workflow (Release-APK via `flutter build apk
            // --release`, siehe README) wie bisher debug-signiert nutzbar.
            // AAB-Builds werden ohne Keystore abgelehnt (siehe unten).
            signingConfig =
                if (hasReleaseKeystore) {
                    signingConfigs.getByName("release")
                } else {
                    signingConfigs.getByName("debug")
                }
        }
    }
}

// Store-Artefakt (AAB) nur mit echtem Release-Keystore bauen: Ohne
// android/key.properties wäre das Bundle debug-signiert und für Play/F-Droid
// unbrauchbar (Ticket #128).
tasks.matching { it.name.startsWith("bundle") && it.name.endsWith("Release") }.configureEach {
    doFirst {
        if (!hasReleaseKeystore) {
            throw GradleException(
                "AAB-Build abgelehnt: android/key.properties fehlt. " +
                    "Bitte Release-Keystore anlegen und key.properties befüllen " +
                    "(Anleitung: RELEASE_SIGNING.md).",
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
