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
    val projectRoot = project.projectDir.toPath().root
    val rootProjectRoot = rootProject.projectDir.toPath().root
    if (projectRoot == rootProjectRoot) {
        val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
        project.layout.buildDirectory.value(newSubprojectBuildDir)
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}
subprojects {
    plugins.withId("com.android.base") {
        extensions.findByName("android")?.let { androidExt ->
            try {
                val method = androidExt.javaClass.getMethod("setCompileSdk", Int::class.java)
                method.invoke(androidExt, 36)
            } catch (e: Exception) {
                try {
                    val method = androidExt.javaClass.getMethod("setCompileSdkVersion", Int::class.java)
                    method.invoke(androidExt, 36)
                } catch (ignored: Exception) {}
            }
        }
    }
}


tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
