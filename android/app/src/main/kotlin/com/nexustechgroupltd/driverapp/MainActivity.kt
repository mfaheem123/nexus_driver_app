package com.nexustechgroupltd.driverapp

import android.os.Bundle
import com.baseflow.geolocator.LocationServiceCleaner
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity() {
    private val locationServiceCleaner = LocationServiceCleaner()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        locationServiceCleaner.bind(applicationContext)
    }

    override fun onDestroy() {
        super.onDestroy()
        locationServiceCleaner.stopAndUnbind(applicationContext)
    }
}
