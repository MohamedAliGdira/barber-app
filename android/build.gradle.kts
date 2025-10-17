// Top-level build file for the entire project
import org.gradle.api.tasks.Delete
import org.gradle.api.file.Directory

plugins {
    // Google Services plugin for Firebase
    id("com.google.gms.google-services") version "4.4.2" apply false

    // Firebase Crashlytics plugin (optional)
    id("com.google.firebase.crashlytics") version "3.0.3" apply false
}

buildscript {
    repositories {
        google()
        mavenCentral()
    }
    // (Optional) Only needed for legacy setups:
    // dependencies {
    //     classpath("com.google.gms:google-services:4.4.2")
    // }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Optional: Custom build output folder (can be removed if not used)
val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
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
