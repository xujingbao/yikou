package com.xujingbao.yikou.widget

import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RadialGradient
import android.graphics.Shader
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.core.net.toUri
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.action.actionStartActivity
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.padding
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import com.xujingbao.yikou.MainActivity
import com.xujingbao.yikou.Prefs
import com.xujingbao.yikou.breath.BreathParticles
import com.xujingbao.yikou.breath.BreathSkin

class YikouWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = YikouWidget()
}

/** 桌面小组件：吸满的一帧，点一下直接开始。 */
class YikouWidget : GlanceAppWidget() {
    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val prefs = Prefs(context)
        val chinese = Prefs.chinese(prefs.language)
        val still = renderStill(prefs.skin, 360)
        val start = Intent(context, MainActivity::class.java)
            .setAction(Intent.ACTION_VIEW)
            .setData("yikou://start".toUri())
        provideContent {
            Box(
                GlanceModifier
                    .fillMaxSize()
                    .background(ColorProvider(Color.Black))
                    .cornerRadius(20.dp)
                    .clickable(actionStartActivity(start)),
                contentAlignment = Alignment.Center,
            ) {
                Image(ImageProvider(still), contentDescription = null, modifier = GlanceModifier.fillMaxSize())
                Box(GlanceModifier.fillMaxSize().padding(14.dp), contentAlignment = Alignment.BottomStart) {
                    Column {
                        Text(
                            if (chinese) "一口" else "Yikou",
                            style = TextStyle(color = ColorProvider(Color.White), fontSize = 16.sp, fontWeight = FontWeight.Bold),
                        )
                        Text(
                            if (chinese) "点一下开始" else "Tap to start",
                            style = TextStyle(color = ColorProvider(Color.White.copy(alpha = 0.7f)), fontSize = 12.sp),
                        )
                    }
                }
            }
        }
    }

    private fun renderStill(skin: BreathSkin, side: Int): Bitmap {
        val bitmap = Bitmap.createBitmap(side, side, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val sample = BreathParticles.still()
        val center = side / 2f
        val (radius, glow) = BreathParticles.field(sample, side.toFloat(), skin)
        val fieldPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = RadialGradient(center, center, radius, glow.toArgb(), Color.Transparent.toArgb(), Shader.TileMode.CLAMP)
        }
        canvas.drawCircle(center, center, radius, fieldPaint)
        val dotPaint = Paint(Paint.ANTI_ALIAS_FLAG)
        BreathParticles.forEachDot(sample, 0.0, skin, side.toFloat()) { dot ->
            dotPaint.color = dot.color.toArgb()
            canvas.drawCircle(dot.x, dot.y, dot.radius, dotPaint)
        }
        return bitmap
    }
}
