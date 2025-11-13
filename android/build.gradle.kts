
plugins {
    // ...other plugins
    id("com.google.gms.google-services") version "4.4.4" apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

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

// Ensure all Android modules (including plugins like alan_voice) use Java 17 and Kotlin JVM 17
// (Removed global Java/Kotlin overrides to avoid finalization issues)

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
