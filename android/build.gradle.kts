allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Custom build directory for root project
val customBuildDir = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(customBuildDir)

// Setting custom build directory for subprojects
subprojects {
    val subprojectBuildDir = customBuildDir.dir(project.name)
    project.layout.buildDirectory.value(subprojectBuildDir)
    
    // Ensuring subprojects depend on the :app project
    project.evaluationDependsOn(":app")
}

// Clean task to delete custom build directory
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
