package app.bayan.bayan

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import io.flutter.plugin.common.EventChannel

/** Sends [magnetic heading, error in degrees or -1, tilt in degrees]. */
class Compass(context: Context) : EventChannel.StreamHandler, SensorEventListener {
    private val manager = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private val rotation: Sensor? = manager.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
    private val field: Sensor? = manager.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
    private var sink: EventChannel.EventSink? = null
    private var error = -1.0
    private var last = 0L

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        if (rotation == null || field == null) {
            events.error("none", null, null)
            return
        }
        sink = events
        manager.registerListener(this, rotation, SensorManager.SENSOR_DELAY_UI)
        manager.registerListener(this, field, SensorManager.SENSOR_DELAY_UI)
    }

    override fun onCancel(arguments: Any?) {
        manager.unregisterListener(this)
        sink = null
    }

    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) {
        if (sensor.type != Sensor.TYPE_MAGNETIC_FIELD) return
        error = when (accuracy) {
            SensorManager.SENSOR_STATUS_ACCURACY_HIGH -> 8.0
            SensorManager.SENSOR_STATUS_ACCURACY_MEDIUM -> 18.0
            SensorManager.SENSOR_STATUS_ACCURACY_LOW -> 45.0
            else -> -1.0
        }
    }

    override fun onSensorChanged(event: SensorEvent) {
        if (event.sensor.type != Sensor.TYPE_ROTATION_VECTOR) return
        if (event.timestamp - last < 40_000_000L) return
        last = event.timestamp
        val m = FloatArray(9)
        val o = FloatArray(3)
        SensorManager.getRotationMatrixFromVector(m, event.values)
        val up = m[7] // the phone's top edge pointing up
        if (Math.abs(up) > 0.7) SensorManager.remapCoordinateSystem(m.clone(), SensorManager.AXIS_X, SensorManager.AXIS_Z, m)
        SensorManager.getOrientation(m, o)
        val heading = (Math.toDegrees(o[0].toDouble()) + 360) % 360
        sink?.success(listOf(heading, error, Math.toDegrees(Math.asin(Math.abs(up).coerceAtMost(1f).toDouble()))))
    }
}
