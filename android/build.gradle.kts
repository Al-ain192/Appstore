// Archivo: android/build.gradle.kts

// 🔧 Define los plugins globales disponibles
plugins {
    id("com.android.application") apply false
    id("org.jetbrains.kotlin.android") apply false
}

// 🔧 Define repositorios globales
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// 🔧 Agregamos el classpath para Google Services (Firebase)
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath("com.google.gms:google-services:4.4.2")
    }
}

// 🔧 Mantener esta parte del sistema Flutter
val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
