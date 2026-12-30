package com.baseflow.geolocator;

import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.ServiceConnection;
import android.os.IBinder;

import androidx.annotation.Nullable;

/**
 * Stops geolocator's foreground location service when the app's activity is destroyed.
 *
 * <p>firebase_messaging keeps a second Flutter engine alive for background messages, so geolocator
 * believes it is still in use and leaves the service (and its "You are online" notification)
 * running after the app is swiped away. Its listener count then never returns to 1, and going
 * offline after reopening the app can no longer stop the service.
 *
 * <p>Lives in geolocator's package because the service binder is package-private.
 */
public final class LocationServiceCleaner {
  @Nullable private GeolocatorLocationService service;
  private boolean bound = false;

  private final ServiceConnection connection =
      new ServiceConnection() {
        @Override
        public void onServiceConnected(ComponentName name, IBinder binder) {
          if (binder instanceof GeolocatorLocationService.LocalBinder) {
            service = ((GeolocatorLocationService.LocalBinder) binder).getLocationService();
          }
        }

        @Override
        public void onServiceDisconnected(ComponentName name) {
          service = null;
        }
      };

  public void bind(Context context) {
    bound =
        context.bindService(
            new Intent(context, GeolocatorLocationService.class),
            connection,
            Context.BIND_AUTO_CREATE);
  }

  /** Call after the activity's Flutter engine has been destroyed. */
  public void stopAndUnbind(Context context) {
    // True only while exactly one position stream is still registered.
    if (service != null && service.canStopLocationService(true)) {
      service.stopLocationService();
      service.disableBackgroundMode();
    }
    service = null;
    if (bound) {
      context.unbindService(connection);
      bound = false;
    }
  }
}
