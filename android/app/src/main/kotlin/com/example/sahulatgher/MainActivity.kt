package com.example.sahulatgher

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.net.Uri
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.sahulatgher/location"
    private val LOCATION_PERMISSION_REQUEST_CODE = 1001
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "requestLocationPermission" -> {
                    val fineGranted = ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
                    val coarseGranted = ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED

                    if (fineGranted || coarseGranted) {
                        fetchLocation(result)
                    } else {
                        pendingResult = result
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION),
                            LOCATION_PERMISSION_REQUEST_CODE
                        )
                    }
                }
                "getCurrentLocation" -> {
                    fetchLocation(result)
                }
                "openUrl" -> {
                    val url = call.argument<String>("url")
                    if (url.isNullOrBlank()) {
                        result.success(false)
                    } else {
                        try {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == LOCATION_PERMISSION_REQUEST_CODE) {
            val granted = grantResults.isNotEmpty() && grantResults.any { it == PackageManager.PERMISSION_GRANTED }
            val res = pendingResult
            pendingResult = null
            if (granted) {
                if (res != null) {
                    fetchLocation(res)
                }
            } else {
                res?.success(mapOf("status" to "denied"))
            }
        }
    }

    private fun fetchLocation(result: MethodChannel.Result) {
        val locationManager = getSystemService(Context.LOCATION_SERVICE) as? LocationManager
        if (locationManager == null) {
            result.success(mapOf("status" to "error", "message" to "LocationManager not available"))
            return
        }

        val fineGranted = ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
        val coarseGranted = ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED

        if (!fineGranted && !coarseGranted) {
            result.success(mapOf("status" to "permission_not_granted"))
            return
        }

        try {
            val providers = listOf(
                LocationManager.GPS_PROVIDER,
                LocationManager.NETWORK_PROVIDER,
                LocationManager.PASSIVE_PROVIDER
            )
            var bestLocation: Location? = null
            for (p in providers) {
                try {
                    if (locationManager.isProviderEnabled(p)) {
                        val loc = locationManager.getLastKnownLocation(p)
                        if (loc != null && (bestLocation == null || loc.time > bestLocation.time)) {
                            bestLocation = loc
                        }
                    }
                } catch (_: Exception) {}
            }

            // If we have a recent location (< 2 minutes old), return it immediately
            val twoMinutesMs = 2 * 60 * 1000L
            if (bestLocation != null && (System.currentTimeMillis() - bestLocation.time) <= twoMinutesMs) {
                result.success(mapOf(
                    "status" to "granted",
                    "latitude" to bestLocation.latitude,
                    "longitude" to bestLocation.longitude
                ))
                return
            }

            val activeProviders = listOf(
                LocationManager.GPS_PROVIDER,
                LocationManager.NETWORK_PROVIDER
            ).filter {
                try { locationManager.isProviderEnabled(it) } catch (_: Exception) { false }
            }

            if (activeProviders.isEmpty()) {
                if (bestLocation != null) {
                    result.success(mapOf(
                        "status" to "granted",
                        "latitude" to bestLocation.latitude,
                        "longitude" to bestLocation.longitude
                    ))
                } else {
                    result.success(mapOf("status" to "location_disabled"))
                }
                return
            }

            var replied = false
            val handler = Handler(Looper.getMainLooper())
            lateinit var listener: LocationListener

            val timeoutRunnable = Runnable {
                if (!replied) {
                    replied = true
                    try { locationManager.removeUpdates(listener) } catch (_: Exception) {}
                    if (bestLocation != null) {
                        result.success(mapOf(
                            "status" to "granted",
                            "latitude" to bestLocation!!.latitude,
                            "longitude" to bestLocation!!.longitude
                        ))
                    } else {
                        result.success(mapOf("status" to "timeout"))
                    }
                }
            }

            listener = object : LocationListener {
                override fun onLocationChanged(location: Location) {
                    if (!replied) {
                        replied = true
                        handler.removeCallbacks(timeoutRunnable)
                        try { locationManager.removeUpdates(this) } catch (_: Exception) {}
                        result.success(mapOf(
                            "status" to "granted",
                            "latitude" to location.latitude,
                            "longitude" to location.longitude
                        ))
                    }
                }
                override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
                override fun onProviderEnabled(provider: String) {}
                override fun onProviderDisabled(provider: String) {}
            }

            for (p in activeProviders) {
                try {
                    locationManager.requestLocationUpdates(p, 0L, 0f, listener, Looper.getMainLooper())
                } catch (_: Exception) {}
            }
            handler.postDelayed(timeoutRunnable, 6000L)
        } catch (e: Exception) {
            result.success(mapOf("status" to "error", "message" to e.localizedMessage))
        }
    }
}

