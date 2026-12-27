import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Chave de upload da Play, fora do git (ver README, "Publicar na Play Store").
// Sem o arquivo, o APK de release sai com a chave de debug, que serve para
// instalar direto no aparelho; o .aab não é gerado, porque a Play o recusaria.
val arquivoDaChave = rootProject.file("key.properties")
val chave = Properties().apply {
    if (arquivoDaChave.exists()) arquivoDaChave.inputStream().use { load(it) }
}

fun campoDaChave(nome: String): String =
    chave.getProperty(nome)?.trim()?.takeIf { it.isNotEmpty() }
        ?: throw GradleException("android/key.properties está sem \"$nome\".")

gradle.taskGraph.whenReady {
    if (hasTask("${project.path}:bundleRelease") && !arquivoDaChave.exists()) {
        throw GradleException(
            "Falta o android/key.properties: sem ele o .aab sairia com a chave de " +
                "debug e a Play recusaria. Veja \"Publicar na Play Store\" no README.",
        )
    }
}

android {
    namespace = "com.safeyoutube.safeyoutube"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // O pacote do app na Play ("Burrow"), fixo desde a criação no Console.
        // O `namespace` acima continua o antigo: é só onde fica o código Kotlin.
        applicationId = "com.burrowkids.app"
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
        if (arquivoDaChave.exists()) {
            create("release") {
                storeFile = file(campoDaChave("storeFile"))
                storePassword = campoDaChave("storePassword")
                keyAlias = campoDaChave("keyAlias")
                keyPassword = campoDaChave("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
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
    // O controle por perto sem rede em volta (NearbyDoControle.kt). As
    // permissões de localização que ela traz saem no manifesto: o Nearby só
    // é usado do Android 13 em diante, que não precisa delas.
    implementation("com.google.android.gms:play-services-nearby:19.3.0")
}
