package com.noor.islamic.noor_app

import android.content.Context
import android.hardware.GeomagneticField
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import kotlin.math.atan2
import kotlin.math.cos
import kotlin.math.sin

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val manager = getSystemService(Context.SENSOR_SERVICE) as SensorManager

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "mathoor/compass")
            .setStreamHandler(object : EventChannel.StreamHandler {
                private var listener: SensorEventListener? = null

                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    val sensor = manager.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
                    if (sensor == null) {
                        events.error("NO_SENSOR", "No compass sensor", null)
                        return
                    }
                    val args = arguments as Map<*, *>
                    // الفرق بين الشمال المغناطيسي والشمال الحقيقي
                    val declination = GeomagneticField(
                        (args["lat"] as Number).toFloat(),
                        (args["lon"] as Number).toFloat(),
                        0f,
                        System.currentTimeMillis()
                    ).declination

                    listener = object : SensorEventListener {
                        private val matrix = FloatArray(9)
                        private val angles = FloatArray(3)
                        private var x = 0.0
                        private var y = 0.0
                        private var started = false
                        private var accuracy = SensorManager.SENSOR_STATUS_ACCURACY_HIGH

                        override fun onSensorChanged(event: SensorEvent) {
                            SensorManager.getRotationMatrixFromVector(matrix, event.values)
                            SensorManager.getOrientation(matrix, angles)
                            // تنعيم الحركة
                            val k = if (started) 0.2 else 1.0
                            started = true
                            x += k * (cos(angles[0].toDouble()) - x)
                            y += k * (sin(angles[0].toDouble()) - y)
                            val heading =
                                (Math.toDegrees(atan2(y, x)) + declination + 360) % 360
                            events.success(
                                mapOf("heading" to heading, "accuracy" to accuracy)
                            )
                        }

                        override fun onAccuracyChanged(s: Sensor?, value: Int) {
                            accuracy = value
                        }
                    }
                    manager.registerListener(listener!!, sensor, SensorManager.SENSOR_DELAY_UI)
                }

                override fun onCancel(arguments: Any?) {
                    listener?.let { manager.unregisterListener(it) }
                    listener = null
                }
            })
    }
}
