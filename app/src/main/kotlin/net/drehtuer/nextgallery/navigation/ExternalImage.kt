package net.drehtuer.nextgallery.navigation

import android.content.ContentResolver
import android.content.Intent
import android.provider.MediaStore

/** Unofficial, but older camera apps still use it to open the last photo (D65). */
internal const val ACTION_CAMERA_REVIEW = "com.android.camera.action.REVIEW"

private val openImageActions = setOf(Intent.ACTION_VIEW, MediaStore.ACTION_REVIEW, ACTION_CAMERA_REVIEW)

/** The image another app asked to open, or null if the app was started normally. */
fun Intent.externalImageUri(): String? = data
    ?.takeIf { action in openImageActions && it.scheme == ContentResolver.SCHEME_CONTENT }
    ?.takeIf { type?.startsWith("image/") == true }
    ?.toString()
