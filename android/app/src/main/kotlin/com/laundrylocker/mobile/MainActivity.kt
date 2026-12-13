package com.laundrylocker.mobile

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.hardware.display.DisplayManager
import android.os.Build
import android.view.Display
import android.view.Surface
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import kotlin.math.abs

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Phiên bản Android cho PlatformInfo (lib/core/services/platform_info.dart).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lockr/platform")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "sdkInt" -> result.success(Build.VERSION.SDK_INT)
                    else -> result.notImplemented()
                }
            }

        // Hướng la bàn (0..360 độ theo chiều kim đồng hồ từ Bắc) cho màn hình chỉ đường.
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "lockr/compass")
            .setStreamHandler(CompassStreamHandler(applicationContext))
    }
}

private class CompassStreamHandler(private val context: Context) : EventChannel.StreamHandler, SensorEventListener {
    private val sensorManager = context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
    private var sink: EventChannel.EventSink? = null
    private var hasRotationVector = false

    private val gravity = FloatArray(3)
    private val geomagnetic = FloatArray(3)
    private var hasGravity = false
    private var hasGeomagnetic = false

    private val rotationMatrix = FloatArray(9)
    private val remappedMatrix = FloatArray(9)
    private val uprightMatrix = FloatArray(9)
    private val orientation = FloatArray(3)

    private var smoothedDeg: Double? = null
    private var lastEmitMs: Long = 0L

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
        smoothedDeg = null
        lastEmitMs = 0L
        hasGravity = false
        hasGeomagnetic = false

        val sm = sensorManager ?: return
        val rotSensor = sm.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
        if (rotSensor != null) {
            hasRotationVector = true
            sm.registerListener(this, rotSensor, SensorManager.SENSOR_DELAY_UI)
            return
        }
        hasRotationVector = false
        val acc = sm.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
        val mag = sm.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
        if (acc != null && mag != null) {
            sm.registerListener(this, acc, SensorManager.SENSOR_DELAY_UI)
            sm.registerListener(this, mag, SensorManager.SENSOR_DELAY_UI)
        }
    }

    override fun onCancel(arguments: Any?) {
        sensorManager?.unregisterListener(this)
        sink = null
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit

    override fun onSensorChanged(event: SensorEvent) {
        val currentSink = sink ?: return
        when (event.sensor.type) {
            Sensor.TYPE_ROTATION_VECTOR -> {
                SensorManager.getRotationMatrixFromVector(rotationMatrix, event.values)
                emitAzimuth(currentSink)
            }
            Sensor.TYPE_ACCELEROMETER -> if (!hasRotationVector) {
                System.arraycopy(event.values, 0, gravity, 0, 3)
                hasGravity = true
                if (hasGeomagnetic && SensorManager.getRotationMatrix(rotationMatrix, null, gravity, geomagnetic)) {
                    emitAzimuth(currentSink)
                }
            }
            Sensor.TYPE_MAGNETIC_FIELD -> if (!hasRotationVector) {
                System.arraycopy(event.values, 0, geomagnetic, 0, 3)
                hasGeomagnetic = true
                if (hasGravity && SensorManager.getRotationMatrix(rotationMatrix, null, gravity, geomagnetic)) {
                    emitAzimuth(currentSink)
                }
            }
        }
    }

    private fun currentDisplayRotation(): Int {
        val dm = context.getSystemService(Context.DISPLAY_SERVICE) as? DisplayManager
        val display = dm?.getDisplay(Display.DEFAULT_DISPLAY)
        return display?.rotation ?: Surface.ROTATION_0
    }

    private fun emitAzimuth(currentSink: EventChannel.EventSink) {
        val (axisX, axisY) = when (currentDisplayRotation()) {
            Surface.ROTATION_90 -> SensorManager.AXIS_Y to SensorManager.AXIS_MINUS_X
            Surface.ROTATION_180 -> SensorManager.AXIS_MINUS_X to SensorManager.AXIS_MINUS_Y
            Surface.ROTATION_270 -> SensorManager.AXIS_MINUS_Y to SensorManager.AXIS_X
            else -> SensorManager.AXIS_X to SensorManager.AXIS_Y
        }
        SensorManager.remapCoordinateSystem(rotationMatrix, axisX, axisY, remappedMatrix)
        SensorManager.getOrientation(remappedMatrix, orientation)

        // Khi cầm điện thoại dựng đứng (>45°), chiếu trục Z làm trục tiến để hướng mũi tên vẫn chỉ đúng phía trước.
        val pitch = orientation[1].toDouble()
        val azimuthRad = if (abs(pitch) > Math.PI / 4.0) {
            SensorManager.remapCoordinateSystem(remappedMatrix, SensorManager.AXIS_X, SensorManager.AXIS_Z, uprightMatrix)
            SensorManager.getOrientation(uprightMatrix, orientation)
            orientation[0].toDouble()
        } else {
            orientation[0].toDouble()
        }

        val rawDeg = (Math.toDegrees(azimuthRad) + 360.0) % 360.0
        val prev = smoothedDeg
        val next = if (prev == null) {
            rawDeg
        } else {
            val delta = ((rawDeg - prev + 540.0) % 360.0) - 180.0
            (prev + 0.24 * delta + 360.0) % 360.0
        }

        val now = System.currentTimeMillis()
        val changed = prev == null || abs(((next - prev + 540.0) % 360.0) - 180.0) >= 1.2
        if (changed && (prev == null || now - lastEmitMs >= 45)) {
            smoothedDeg = next
            lastEmitMs = now
            currentSink.success(next)
        }
    }
}
