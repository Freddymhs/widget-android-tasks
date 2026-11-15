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
// home_widget 0.9.1 declara dependencias dinámicas ("2.+", "1.+") que hoy resuelven a
// versiones que este build no compila:
// - work-runtime-ktx 2.12 (JVM 11) → "Cannot inline bytecode built with JVM target 11".
//   Se fija la que pide workmanager 0.6.0.
// - glance-appwidget 1.3.0-alpha02 → exige compileSdk 37 y AGP 9.1. Se fija la última estable.
val androidxWorkVersion = "2.9.0"
val glanceVersion = "1.1.1"
subprojects {
    configurations.configureEach {
        resolutionStrategy.force(
            "androidx.work:work-runtime:$androidxWorkVersion",
            "androidx.work:work-runtime-ktx:$androidxWorkVersion",
            "androidx.glance:glance-appwidget:$glanceVersion",
        )
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
