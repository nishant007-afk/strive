package com.strive.app;

import android.app.AppOpsManager;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.os.Process;
import android.provider.Settings;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {

    @Override
    public void configureFlutterEngine(FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), "strive/system")
                .setMethodCallHandler((call, result) -> {
                    switch (call.method) {
                        case "hasUsageAccess": {
                            AppOpsManager appOps =
                                    (AppOpsManager) getSystemService(Context.APP_OPS_SERVICE);
                            int mode;
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                                mode = appOps.unsafeCheckOpNoThrow(
                                        AppOpsManager.OPSTR_GET_USAGE_STATS,
                                        Process.myUid(),
                                        getPackageName());
                            } else {
                                mode = appOps.checkOpNoThrow(
                                        AppOpsManager.OPSTR_GET_USAGE_STATS,
                                        Process.myUid(),
                                        getPackageName());
                            }
                            result.success(mode == AppOpsManager.MODE_ALLOWED);
                            break;
                        }
                        case "openUsageAccessSettings": {
                            startActivity(new Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS));
                            result.success(true);
                            break;
                        }
                        default:
                            result.notImplemented();
                            break;
                    }
                });
    }
}
