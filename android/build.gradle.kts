allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Define a custom build directory for the root project
val newBuildDir = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.set(newBuildDir)

// Configure subprojects to use their own build directories under the custom root build directory
subprojects {
    afterEvaluate {
        val newSubprojectBuildDir = newBuildDir.dir(project.name)
        project.layout.buildDirectory.set(newSubprojectBuildDir)
    }
}

// Update the clean task to ensure it deletes the custom build directory safely
tasks.register<Delete>("clean") {
    delete(newBuildDir.asFile)
}
