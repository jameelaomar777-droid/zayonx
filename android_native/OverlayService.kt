package __PACKAGE__

import android.app.*
import android.content.Intent
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.view.*
import android.widget.TextView
import androidx.core.app.NotificationCompat

class OverlayService : Service() {
    private var wm: WindowManager? = null
    private var view: View? = null
    override fun onBind(intent: Intent?): IBinder? = null
    override fun onCreate() {
        super.onCreate()
        if (Build.VERSION.SDK_INT >= 26) {
            val ch = NotificationChannel("zayon_overlay", "ZAYON Overlay", NotificationManager.IMPORTANCE_LOW)
            (getSystemService(NOTIFICATION_SERVICE) as NotificationManager).createNotificationChannel(ch)
            val n = NotificationCompat.Builder(this, "zayon_overlay").setContentTitle("ZAYON Tools").setContentText("النافذة العائمة شغالة").setSmallIcon(android.R.drawable.ic_dialog_info).build()
            startForeground(1, n)
        }
    }
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (view == null) {
            wm = getSystemService(WINDOW_SERVICE) as WindowManager
            val tv = TextView(this)
            tv.text = "ZAYON • FPS • Tools"
            tv.setPadding(24, 16, 24, 16)
            tv.setTextColor(-1)
            tv.setBackgroundColor(-16777216)
            val type = if (Build.VERSION.SDK_INT >= 26) WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY else WindowManager.LayoutParams.TYPE_PHONE
            val params = WindowManager.LayoutParams(WindowManager.LayoutParams.WRAP_CONTENT, WindowManager.LayoutParams.WRAP_CONTENT, type, WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE, PixelFormat.TRANSLUCENT)
            params.gravity = Gravity.TOP or Gravity.START
            params.x = 20; params.y = 200
            wm?.addView(tv, params)
            view = tv
            tv.setOnTouchListener(object : View.OnTouchListener {
                var dx = 0; var dy = 0
                override fun onTouch(v: View, e: MotionEvent): Boolean {
                    when (e.action) {
                        MotionEvent.ACTION_DOWN -> { dx = e.rawX.toInt() - params.x; dy = e.rawY.toInt() - params.y }
                        MotionEvent.ACTION_MOVE -> { params.x = e.rawX.toInt() - dx; params.y = e.rawY.toInt() - dy; wm?.updateViewLayout(v, params) }
                    }
                    return true
                }
            })
        }
        return START_STICKY
    }
    override fun onDestroy() { try { wm?.removeView(view) } catch (_: Exception) {}; super.onDestroy() }
}
