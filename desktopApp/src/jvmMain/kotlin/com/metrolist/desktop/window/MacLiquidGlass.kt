/*
 * Metrolist Project (C) 2026
 * Licensed under GPL-3.0 | See git history for contributors
 */

package com.metrolist.desktop.window

import com.metrolist.desktop.utils.AppLogger
import com.metrolist.shared.utils.OsUtil
import com.sun.jna.Library
import com.sun.jna.Native
import java.io.File
import java.awt.Color as AwtColor

internal fun macGlassTransparentColor(): AwtColor = AwtColor(0, 0, 0, 0)

internal fun macLiquidGlassAvailable(): Boolean =
    OsUtil.isMac && MacLiquidGlassLibrary.INSTANCE?.metrolist_glass_available() == 1

private interface MacLiquidGlassLibrary : Library {
    fun metrolist_glass_available(): Int

    fun metrolist_install_glass()

    companion object {
        val INSTANCE: MacLiquidGlassLibrary? by lazy { load() }

        private fun load(): MacLiquidGlassLibrary? {
            if (!OsUtil.isMac) return null
            val libraryName = "metrolistglass"
            val resources = System.getProperty("compose.application.resources.dir")?.let(::File)
            val dylib = resources?.resolve("macos/lib$libraryName.dylib")
            val path = dylib?.takeIf(File::isFile)?.absolutePath ?: libraryName
            return runCatching { Native.load(path, MacLiquidGlassLibrary::class.java) }
                .onFailure { AppLogger.warning("Main", "macOS liquid glass unavailable", it) }
                .getOrNull()
        }
    }
}

/** Installs the native NSGlassEffectView backdrop behind the Compose window. */
internal fun installMacLiquidGlass() {
    val library = MacLiquidGlassLibrary.INSTANCE ?: return
    if (library.metrolist_glass_available() != 1) return
    runCatching(library::metrolist_install_glass)
        .onFailure { AppLogger.warning("Main", "Failed to install macOS liquid glass", it) }
}
