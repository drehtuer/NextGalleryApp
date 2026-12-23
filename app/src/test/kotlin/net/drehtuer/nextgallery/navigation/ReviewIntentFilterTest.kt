package net.drehtuer.nextgallery.navigation

import android.app.Application
import android.content.Intent
import android.provider.MediaStore
import androidx.core.net.toUri
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import net.drehtuer.nextgallery.MainActivity
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** Checks the manifest: Android offers the app to camera apps that ask to review a photo. */
// Plain Application: this test needs no Hilt components.
@RunWith(AndroidJUnit4::class)
@Config(application = Application::class)
class ReviewIntentFilterTest {
    private fun activityFor(action: String): String? {
        val intent = Intent(action).setDataAndType("content://media/1".toUri(), "image/jpeg")
        val packageManager = ApplicationProvider.getApplicationContext<Application>().packageManager
        return packageManager.resolveActivity(intent, 0)?.activityInfo?.name
    }

    @Test
    fun manifest_review_resolvesToMainActivity() {
        assertEquals(MainActivity::class.java.name, activityFor(MediaStore.ACTION_REVIEW))
    }

    @Test
    fun manifest_cameraReview_resolvesToMainActivity() {
        assertEquals(MainActivity::class.java.name, activityFor(ACTION_CAMERA_REVIEW))
    }
}
