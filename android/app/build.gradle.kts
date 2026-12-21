import java.util.Properties

// Đọc key Maps SDK từ android/local.properties (file này không commit lên git):
//   MAPS_API_KEY=AIza...
val localProperties = Properties().apply {
    val file = rootProject.file("local.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

// Khóa ký bản release: android/key.properties + android/app/upload-keystore.jks
// (cả hai không commit). Mất khóa thì không thể phát hành bản cập nhật cài đè.
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firebase: chỉ bật khi có google-services.json (tải từ Firebase Console, không
// commit). Thiếu file thì vẫn build được, chỉ là không thống kê lượt sử dụng.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
} else {
    logger.warn("Thiếu android/app/google-services.json: bản build này không có Firebase Analytics.")
}

android {
    namespace = "com.example.lo_trinh_toi_uu"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Mã định danh app. Không đổi nữa sau khi đã phát hành: đổi là thành app khác.
        applicationId = "com.lotrinhtoiuu.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Điền vào ${MAPS_API_KEY} trong AndroidManifest.xml.
        manifestPlaceholders["MAPS_API_KEY"] =
            localProperties.getProperty("MAPS_API_KEY") ?: ""
    }

    // Lint (AGP 9.3) bị crash khi phân tích google_maps_flutter_android lúc build
    // release ("Unexpected failure during lint analysis of Convert.java").
    // Tắt bước lint tự động của bản release; không ảnh hưởng nội dung APK.
    lint {
        checkReleaseBuilds = false
    }

    signingConfigs {
        if (keyProperties.getProperty("storeFile") != null) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Có key.properties thì ký bằng khóa release, không thì tạm dùng khóa debug.
            signingConfig = signingConfigs.findByName("release")
                ?: signingConfigs.getByName("debug")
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
