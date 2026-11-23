.class final Lru/freedgi/moscow/transit/UpdateManager$UpdateReceiver;
.super Landroid/content/BroadcastReceiver;
.source "UpdateManager.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lru/freedgi/moscow/transit/UpdateManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = "UpdateReceiver"
.end annotation


# instance fields
.field private final activity:Landroid/app/Activity;

.field private final downloadId:J


# direct methods
.method constructor <init>(Landroid/app/Activity;J)V
    .registers 4

    .prologue
    .line 284
    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V

    .line 285
    iput-object p1, p0, Lru/freedgi/moscow/transit/UpdateManager$UpdateReceiver;->activity:Landroid/app/Activity;

    .line 286
    iput-wide p2, p0, Lru/freedgi/moscow/transit/UpdateManager$UpdateReceiver;->downloadId:J

    .line 287
    return-void
.end method


# virtual methods
.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .registers 7

    .prologue
    .line 290
    const-string v0, "extra_download_id"

    const-wide/16 v2, -0x1

    invoke-virtual {p2, v0, v2, v3}, Landroid/content/Intent;->getLongExtra(Ljava/lang/String;J)J

    move-result-wide v0

    .line 291
    iget-wide v2, p0, Lru/freedgi/moscow/transit/UpdateManager$UpdateReceiver;->downloadId:J

    cmp-long v0, v0, v2

    if-eqz v0, :cond_f

    .line 314
    :goto_e
    return-void

    .line 295
    :cond_f
    :try_start_f
    iget-object v0, p0, Lru/freedgi/moscow/transit/UpdateManager$UpdateReceiver;->activity:Landroid/app/Activity;

    invoke-virtual {v0, p0}, Landroid/app/Activity;->unregisterReceiver(Landroid/content/BroadcastReceiver;)V
    :try_end_14
    .catch Ljava/lang/Exception; {:try_start_f .. :try_end_14} :catch_4f

    .line 298
    :goto_14
    iget-object v0, p0, Lru/freedgi/moscow/transit/UpdateManager$UpdateReceiver;->activity:Landroid/app/Activity;

    const-string v1, "download"

    .line 299
    invoke-virtual {v0, v1}, Landroid/app/Activity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/DownloadManager;

    .line 300
    iget-wide v2, p0, Lru/freedgi/moscow/transit/UpdateManager$UpdateReceiver;->downloadId:J

    invoke-virtual {v0, v2, v3}, Landroid/app/DownloadManager;->getUriForDownloadedFile(J)Landroid/net/Uri;

    move-result-object v0

    .line 301
    if-nez v0, :cond_2e

    .line 302
    iget-object v0, p0, Lru/freedgi/moscow/transit/UpdateManager$UpdateReceiver;->activity:Landroid/app/Activity;

    const-string v1, "\u041d\u0435 \u0443\u0434\u0430\u043b\u043e\u0441\u044c \u0441\u043a\u0430\u0447\u0430\u0442\u044c \u043e\u0431\u043d\u043e\u0432\u043b\u0435\u043d\u0438\u0435. \u041f\u043e\u043f\u0440\u043e\u0431\u0443\u0439\u0442\u0435 \u0435\u0449\u0451 \u0440\u0430\u0437."

    # invokes: Lru/freedgi/moscow/transit/UpdateManager;->toast(Landroid/content/Context;Ljava/lang/String;)V
    invoke-static {v0, v1}, Lru/freedgi/moscow/transit/UpdateManager;->access$100(Landroid/content/Context;Ljava/lang/String;)V

    goto :goto_e

    .line 305
    :cond_2e
    new-instance v1, Landroid/content/Intent;

    const-string v2, "android.intent.action.VIEW"

    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    .line 306
    const-string v2, "application/vnd.android.package-archive"

    invoke-virtual {v1, v0, v2}, Landroid/content/Intent;->setDataAndType(Landroid/net/Uri;Ljava/lang/String;)Landroid/content/Intent;

    .line 307
    const v0, 0x10000001

    invoke-virtual {v1, v0}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    .line 310
    :try_start_40
    iget-object v0, p0, Lru/freedgi/moscow/transit/UpdateManager$UpdateReceiver;->activity:Landroid/app/Activity;

    invoke-virtual {v0, v1}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    :try_end_45
    .catch Ljava/lang/Exception; {:try_start_40 .. :try_end_45} :catch_46

    goto :goto_e

    .line 311
    :catch_46
    move-exception v0

    .line 312
    iget-object v0, p0, Lru/freedgi/moscow/transit/UpdateManager$UpdateReceiver;->activity:Landroid/app/Activity;

    const-string v1, "\u041e\u0442\u043a\u0440\u043e\u0439\u0442\u0435 \u0441\u043a\u0430\u0447\u0430\u043d\u043d\u044b\u0439 \u0444\u0430\u0439\u043b \u0432\u0440\u0443\u0447\u043d\u0443\u044e \u0432 \u043f\u0430\u043f\u043a\u0435 \u0417\u0430\u0433\u0440\u0443\u0437\u043a\u0438."

    # invokes: Lru/freedgi/moscow/transit/UpdateManager;->toast(Landroid/content/Context;Ljava/lang/String;)V
    invoke-static {v0, v1}, Lru/freedgi/moscow/transit/UpdateManager;->access$100(Landroid/content/Context;Ljava/lang/String;)V

    goto :goto_e

    .line 296
    :catch_4f
    move-exception v0

    goto :goto_14
.end method
