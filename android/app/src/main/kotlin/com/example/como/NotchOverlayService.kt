package com.example.como

import android.app.*
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.view.ContextThemeWrapper
import android.view.Gravity
import android.view.LayoutInflater
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import androidx.core.app.NotificationCompat
import com.airbnb.lottie.LottieAnimationView
import com.airbnb.lottie.LottieDrawable

class NotchOverlayService : Service() {

    private var windowManager: WindowManager? = null
    private var overlayView: View? = null
    private var lottieView: LottieAnimationView? = null

    companion object {
        private const val CHANNEL_ID = "notch_animator_channel"
        private const val NOTIFICATION_ID = 1001
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        startForegroundService()
        createOverlay()
    }

    private fun startForegroundService() {
        createNotificationChannel()

        val notificationIntent = Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this, 0, notificationIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        val notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Notch Animator Running")
            .setContentText("Displaying animation around screen notch.")
            .setSmallIcon(android.R.drawable.ic_media_play)
            .setContentIntent(pendingIntent)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Notch Animator Service Channel",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Channel for Notch Animator Foreground Service"
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager?.createNotificationChannel(channel)
        }
    }

    private fun createOverlay() {
        // Inflate the overlay layout
        val contextThemeWrapper = ContextThemeWrapper(this, androidx.appcompat.R.style.Theme_AppCompat_NoActionBar)
        val inflater = LayoutInflater.from(contextThemeWrapper)
        overlayView = inflater.inflate(R.layout.notch_overlay_layout, null)
        lottieView = overlayView?.findViewById(R.id.lottieAnimationView)

        // Set up the WindowManager LayoutParams for a fullscreen non-touchable overlay
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                @Suppress("DEPRECATION")
                WindowManager.LayoutParams.TYPE_PHONE
            },
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                    WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            
            // Allow drawing in the notch area
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS
            }
        }

        // Configure Lottie View behavior
        lottieView?.apply {
            val prefs = getSharedPreferences("como_prefs", Context.MODE_PRIVATE)
            val selected = prefs.getString("selected_animation", "notch_anim.json") ?: "notch_anim.json"
            if (selected == "notch_anim.json") {
                setAnimation("notch_anim.json")
            } else {
                setAnimation("ogeler/$selected")
            }
            repeatCount = LottieDrawable.INFINITE
            playAnimation()
            visibility = View.GONE // Initially hidden until insets calculation finishes
        }

        // Listen for Window Insets to fetch the Notch (DisplayCutout) coordinates
        overlayView?.setOnApplyWindowInsetsListener { _, insets ->
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                val cutout = insets.displayCutout
                val rects = cutout?.boundingRects

                if (!rects.isNullOrEmpty()) {
                    // Find the primary top notch rect (coordinates relative to the screen layout)
                    val notchRect = rects.firstOrNull { it.top == 0 || it.top < 120 }
                    
                    if (notchRect != null && lottieView != null) {
                        val layoutParams = lottieView!!.layoutParams as FrameLayout.LayoutParams
                        
                        // İlk animasyonun boyutuna sadık kalacak şekilde çentik yüksekliği + 16px kullanıyoruz.
                        val animSize = notchRect.height() + 16

                        layoutParams.width = animSize
                        layoutParams.height = animSize
                        
                        // Sola kaydırma oranını belirleyen katsayı.
                        // Bu değeri düşürürseniz (örn. 0.5) animasyon sağa (çentiğe/kameraya doğru) yaklaşır.
                        // Bu değeri artırırsanız (örn. 0.9) sola (çentikten uzağa) kayar.
                        val shiftFactor = 0.65
                        layoutParams.leftMargin = notchRect.left - (animSize * shiftFactor).toInt()
                        
                        // Center vertically relative to the notch
                        layoutParams.topMargin = notchRect.top + (notchRect.height() - animSize) / 2
                        
                        lottieView!!.layoutParams = layoutParams
                        lottieView!!.visibility = View.VISIBLE
                    }
                } else {
                    lottieView?.visibility = View.GONE
                }
            }
            insets
        }

        windowManager?.addView(overlayView, params)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == "UPDATE_ANIMATION") {
            val name = intent.getStringExtra("name")
            if (name != null) {
                updateAnimation(name)
            }
        }
        return super.onStartCommand(intent, flags, startId)
    }

    private fun updateAnimation(name: String) {
        lottieView?.apply {
            if (name == "notch_anim.json") {
                setAnimation("notch_anim.json")
            } else {
                setAnimation("ogeler/$name")
            }
            playAnimation()
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        // Safely remove the overlay from the WindowManager
        if (windowManager != null && overlayView != null) {
            try {
                windowManager?.removeView(overlayView)
            } catch (e: IllegalArgumentException) {
                // View not attached
            }
        }
    }
}
