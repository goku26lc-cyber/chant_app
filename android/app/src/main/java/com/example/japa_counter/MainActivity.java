package com.example.japa_counter;

import android.view.KeyEvent;
import androidx.annotation.NonNull;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private static final String CHANNEL = "volume_key_channel";
    private MethodChannel methodChannel;

    // Only swallow the hardware keys while the counter screen asked for them.
    // (Before: the keys were swallowed on EVERY screen, so the phone's volume
    // buttons were dead everywhere in the app.)
    private boolean listening = false;

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);

        methodChannel = new MethodChannel(
                flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL);

        methodChannel.setMethodCallHandler((call, result) -> {
            switch (call.method) {
                case "startListening":
                    listening = true;
                    result.success(true);
                    break;
                case "stopListening":
                    listening = false;
                    result.success(true);
                    break;
                default:
                    result.notImplemented();
                    break;
            }
        });
    }

    @Override
    public boolean onKeyDown(int keyCode, KeyEvent event) {
        if (listening && isCounterKey(keyCode)) {
            // Holding the button down repeats the key; count only the first press.
            if (event.getRepeatCount() == 0 && methodChannel != null) {
                methodChannel.invokeMethod("onVolumeKeyPressed", null);
            }
            return true; // consume: no volume popup, no volume change
        }
        return super.onKeyDown(keyCode, event);
    }

    @Override
    public boolean onKeyUp(int keyCode, KeyEvent event) {
        if (listening && isCounterKey(keyCode)) return true;
        return super.onKeyUp(keyCode, event);
    }

    private boolean isCounterKey(int keyCode) {
        // Most selfie remotes send VOLUME_UP; some send CAMERA.
        return keyCode == KeyEvent.KEYCODE_VOLUME_UP
                || keyCode == KeyEvent.KEYCODE_VOLUME_DOWN
                || keyCode == KeyEvent.KEYCODE_CAMERA;
    }
}
