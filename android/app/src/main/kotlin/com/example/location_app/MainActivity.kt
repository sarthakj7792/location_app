package com.example.location_app 
import android.location.Location
import android.location.LocationManager
import android.content.Context
import android.os.Build
import android.os.SystemClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "com.mocklocator/mock_location"
    private val MOCK_PROVIDER = LocationManager.GPS_PROVIDER
    private var isMocking = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val locationManager =
            getSystemService(Context.LOCATION_SERVICE) as LocationManager

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger, CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {

                "setMockLocation" -> {
                    val lat = call.argument<Double>("lat") ?: 0.0
                    val lng = call.argument<Double>("lng") ?: 0.0
                    try {
                        if (!isMocking) {
                            locationManager.addTestProvider(
                                MOCK_PROVIDER,
                                false, false, false, false, false,
                                true, true, 1, 2
                            )
                            locationManager.setTestProviderEnabled(
                                MOCK_PROVIDER, true
                            )
                        }
                        val mockLocation = Location(MOCK_PROVIDER).apply {
                            latitude = lat
                            longitude = lng
                            altitude = 0.0
                            accuracy = 1.0f
                            time = System.currentTimeMillis()
                            elapsedRealtimeNanos = SystemClock.elapsedRealtimeNanos()
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                verticalAccuracyMeters = 1.0f
                                speedAccuracyMetersPerSecond = 0.01f
                                bearingAccuracyDegrees = 0.1f
                            }
                        }
                        locationManager.setTestProviderLocation(MOCK_PROVIDER, mockLocation)
                        isMocking = true
                        result.success(true)
                    } catch (e: SecurityException) {
                        result.error(
                            "PERMISSION_DENIED",
                            "Select this app as Mock Location App in Developer Options",
                            e.message
                        )
                    } catch (e: Exception) {
                        result.error("ERROR", e.message, null)
                    }
                }

                "clearMockLocation" -> {
                    try {
                        locationManager.setTestProviderEnabled(MOCK_PROVIDER, false)
                        locationManager.removeTestProvider(MOCK_PROVIDER)
                    } catch (_: Exception) {}
                    isMocking = false
                    result.success(true)
                }

                "isMocking" -> result.success(isMocking)

                else -> result.notImplemented()
            }
        }
    }
}