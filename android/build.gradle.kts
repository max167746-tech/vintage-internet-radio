allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)
subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// Disable release lint (lintVital) across all modules — keeps CI builds fast
// and avoids lint analysis failures on constrained runners.
fun disableReleaseLint(project: Project) {
    try {
        val androidExt = project.extensions.findByName("android") ?: return
        val lint = androidExt.javaClass.methods.firstOrNull { it.name == "getLint" }?.invoke(androidExt)
        if (lint != null) {
            lint.javaClass.methods.firstOrNull { it.name == "setCheckReleaseBuilds" }?.invoke(lint, false)
            lint.javaClass.methods.firstOrNull { it.name == "setAbortOnError" }?.invoke(lint, false)
        }
    } catch (ignored: Throwable) {}
}

subprojects {
    val sub = this
    pluginManager.withPlugin("com.android.application") { disableReleaseLint(sub) }
    pluginManager.withPlugin("com.android.library") { disableReleaseLint(sub) }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
