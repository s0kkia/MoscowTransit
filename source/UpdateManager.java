package ru.freedgi.moscow.transit;

import android.app.Activity;
import android.app.AlertDialog;
import android.app.DownloadManager;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.SharedPreferences;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Build;
import android.os.Environment;
import android.os.Handler;
import android.os.Looper;
import android.provider.Settings;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;

import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;

public final class UpdateManager {

    public static final String VERSION_NAME = "3.7";
    public static final int VERSION_CODE = 37;
    public static final String AUTHOR = "Павлов Роман";

    private static final String MANIFEST_URL =
            "https://raw.githubusercontent.com/s0kkia/MoscowTransit/main/version.json";
    private static final String APK_MIME = "application/vnd.android.package-archive";
    private static final String PREFS = "transit_update";
    private static final String KEY_LAST_CHECK = "last_check";

    private UpdateManager() {
    }

    public static void checkOnStart(final Activity activity) {
        SharedPreferences sp = activity.getSharedPreferences(PREFS, 0);
        long last = sp.getLong(KEY_LAST_CHECK, 0L);
        long now = System.currentTimeMillis();
        if (now - last < 6L * 60L * 60L * 1000L) {
            return;
        }
        sp.edit().putLong(KEY_LAST_CHECK, now).apply();
        new Handler(Looper.getMainLooper()).postDelayed(new Runnable() {
            public void run() {
                checkForUpdates(activity, true);
            }
        }, 2500L);
    }

    public static void checkForUpdates(final Activity activity, final boolean silent) {
        new Thread(new Runnable() {
            public void run() {
                JSONObject result = null;
                String error = null;
                try {
                    result = fetchJson(MANIFEST_URL);
                } catch (Exception e) {
                    error = e.getMessage();
                }
                final JSONObject obj = result;
                final String err = error;
                activity.runOnUiThread(new Runnable() {
                    public void run() {
                        if (activity.isFinishing()) {
                            return;
                        }
                        if (obj == null) {
                            if (!silent) {
                                toast(activity, "Не удалось проверить обновления"
                                        + (err != null ? ": " + err : ""));
                            }
                            return;
                        }
                        try {
                            int remoteCode = obj.optInt("versionCode", 0);
                            String remoteName = obj.optString("versionName",
                                    obj.optString("version", ""));
                            String url = obj.optString("url", "");
                            String changelog = obj.optString("changelog", "");
                            int current = currentVersionCode(activity);
                            if (remoteCode > current && url.length() > 0) {
                                showUpdateDialog(activity, remoteName, changelog, url);
                            } else if (!silent) {
                                toast(activity, "У вас последняя версия " + VERSION_NAME);
                            }
                        } catch (Exception e) {
                            if (!silent) {
                                toast(activity, "Ошибка проверки обновления: " + e.getMessage());
                            }
                        }
                    }
                });
            }
        }, "metro-update-check").start();
    }

    private static JSONObject fetchJson(String urlStr) throws Exception {
        HttpURLConnection c = (HttpURLConnection) new URL(urlStr).openConnection();
        c.setConnectTimeout(15000);
        c.setReadTimeout(15000);
        c.setRequestProperty("User-Agent", "MoscowTransit-Android");
        c.setRequestProperty("Cache-Control", "no-cache");
        int code = c.getResponseCode();
        InputStream in = (code >= 200 && code < 300) ? c.getInputStream() : c.getErrorStream();
        StringBuilder sb = new StringBuilder();
        BufferedReader r = new BufferedReader(new InputStreamReader(in, "UTF-8"));
        String line;
        while ((line = r.readLine()) != null) {
            sb.append(line);
        }
        r.close();
        c.disconnect();
        return new JSONObject(sb.toString());
    }

    private static int currentVersionCode(Context context) {
        try {
            return context.getPackageManager()
                    .getPackageInfo(context.getPackageName(), 0).versionCode;
        } catch (Exception e) {
            return VERSION_CODE;
        }
    }

    private static void showUpdateDialog(final Activity activity, String version,
                                         String changelog, final String url) {
        StringBuilder msg = new StringBuilder();
        msg.append("Доступна новая версия ").append(version).append(".\n\n");
        if (changelog != null && changelog.length() > 0) {
            msg.append(changelog).append("\n\n");
        }
        msg.append("Нажмите «Обновить сейчас» — приложение скачает новую версию "
                + "и откроет установщик. Останется только подтвердить установку.");
        new AlertDialog.Builder(activity)
                .setTitle("Обновление приложения")
                .setMessage(msg.toString())
                .setPositiveButton("Обновить сейчас", new DialogInterface.OnClickListener() {
                    public void onClick(DialogInterface dialog, int which) {
                        startDownload(activity, url);
                    }
                })
                .setNegativeButton("Позже", null)
                .show();
    }

    private static void startDownload(final Activity activity, final String url) {
        try {
            if (Build.VERSION.SDK_INT >= 26
                    && !activity.getPackageManager().canRequestPackageInstalls()) {
                new AlertDialog.Builder(activity)
                        .setTitle("Разрешите установку")
                        .setMessage("Чтобы обновлять приложение, разрешите установку "
                                + "из этого источника, затем нажмите «Проверить обновление» ещё раз.")
                        .setPositiveButton("Открыть настройки",
                                new DialogInterface.OnClickListener() {
                                    public void onClick(DialogInterface dialog, int which) {
                                        Intent i = new Intent(
                                                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                                Uri.parse("package:" + activity.getPackageName()));
                                        activity.startActivity(i);
                                    }
                                })
                        .setNegativeButton("Отмена", null)
                        .show();
                return;
            }
            DownloadManager dm = (DownloadManager) activity
                    .getSystemService(Context.DOWNLOAD_SERVICE);
            String fileName = "MoscowTransit-" + VERSION_NAME + ".apk";
            DownloadManager.Request request = new DownloadManager.Request(Uri.parse(url));
            request.setTitle("Москва Транспорт " + VERSION_NAME);
            request.setDescription("Загрузка обновления...");
            request.setMimeType(APK_MIME);
            request.setNotificationVisibility(
                    DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED);
            request.setDestinationInExternalFilesDir(activity,
                    Environment.DIRECTORY_DOWNLOADS, fileName);
            long id = dm.enqueue(request);
            UpdateReceiver receiver = new UpdateReceiver(activity, id);
            IntentFilter filter = new IntentFilter(DownloadManager.ACTION_DOWNLOAD_COMPLETE);
            if (Build.VERSION.SDK_INT >= 33) {
                activity.registerReceiver(receiver, filter, Context.RECEIVER_EXPORTED);
            } else {
                activity.registerReceiver(receiver, filter);
            }
            toast(activity, "Загрузка обновления началась...");
        } catch (Exception e) {
            toast(activity, "Не удалось начать загрузку: " + e.getMessage());
        }
    }

    public static void showAbout(final Activity activity) {
        String msg = "Москва Транспорт\nВерсия " + VERSION_NAME + "\n\n"
                + "Автор и разработчик: " + AUTHOR + "\n\n"
                + "Интерактивная схема московского метро: линии и станции, "
                + "ближайшие поезда, поиск станций, построение маршрутов "
                + "с пересадками и привязка к геоподложке.\n\n"
                + "Обновления приходят по воздуху с GitHub:\n"
                + "github.com/s0kkia/MoscowTransit";
        new AlertDialog.Builder(activity)
                .setTitle("О программе")
                .setMessage(msg)
                .setPositiveButton("Проверить обновление",
                        new DialogInterface.OnClickListener() {
                            public void onClick(DialogInterface dialog, int which) {
                                checkForUpdates(activity, false);
                            }
                        })
                .setNegativeButton("Закрыть", null)
                .show();
    }

    public static void attachMenu(final Activity activity, LinearLayout parent) {
        TextView about = menuRow(activity, "О программе · v" + VERSION_NAME);
        about.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                showAbout(activity);
            }
        });
        TextView check = menuRow(activity, "Проверить обновление");
        check.setOnClickListener(new View.OnClickListener() {
            public void onClick(View v) {
                checkForUpdates(activity, false);
            }
        });
        parent.addView(about, menuParams(activity));
        parent.addView(check, menuParams(activity));

        TextView credit = new TextView(activity);
        credit.setText("Разработчик: " + AUTHOR + " · v" + VERSION_NAME);
        credit.setTextSize(12f);
        credit.setTextColor(0x99E8EEF5);
        credit.setPadding(dp(activity, 4), dp(activity, 10), dp(activity, 4), dp(activity, 4));
        parent.addView(credit);
    }

    private static TextView menuRow(Activity activity, String text) {
        TextView tv = new TextView(activity);
        tv.setText(text);
        tv.setTextSize(15f);
        tv.setTextColor(0xFFE8EEF5);
        tv.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        tv.setPadding(dp(activity, 14), dp(activity, 14), dp(activity, 14), dp(activity, 14));
        GradientDrawable bg = new GradientDrawable();
        bg.setColor(0x33FFFFFF);
        bg.setCornerRadius(dp(activity, 16));
        tv.setBackground(bg);
        return tv;
    }

    private static LinearLayout.LayoutParams menuParams(Activity activity) {
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT);
        lp.setMargins(0, 0, 0, dp(activity, 6));
        return lp;
    }

    private static int dp(Activity activity, float value) {
        return (int) (value * activity.getResources().getDisplayMetrics().density + 0.5f);
    }

    private static void toast(Context context, String text) {
        Toast.makeText(context, text, Toast.LENGTH_SHORT).show();
    }

    static final class UpdateReceiver extends BroadcastReceiver {
        private final Activity activity;
        private final long downloadId;

        UpdateReceiver(Activity activity, long downloadId) {
            this.activity = activity;
            this.downloadId = downloadId;
        }

        public void onReceive(Context context, Intent intent) {
            long id = intent.getLongExtra(DownloadManager.EXTRA_DOWNLOAD_ID, -1L);
            if (id != downloadId) {
                return;
            }
            try {
                activity.unregisterReceiver(this);
            } catch (Exception ignored) {
            }
            DownloadManager dm = (DownloadManager) activity
                    .getSystemService(Context.DOWNLOAD_SERVICE);
            Uri uri = dm.getUriForDownloadedFile(downloadId);
            if (uri == null) {
                toast(activity, "Не удалось скачать обновление. Попробуйте ещё раз.");
                return;
            }
            Intent install = new Intent(Intent.ACTION_VIEW);
            install.setDataAndType(uri, APK_MIME);
            install.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION
                    | Intent.FLAG_ACTIVITY_NEW_TASK);
            try {
                activity.startActivity(install);
            } catch (Exception e) {
                toast(activity, "Откройте скачанный файл вручную в папке Загрузки.");
            }
        }
    }
}
