.class Lru/freedgi/moscow/transit/UpdateManager$2;
.super Ljava/lang/Object;
.source "UpdateManager.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lru/freedgi/moscow/transit/UpdateManager;->checkForUpdates(Landroid/app/Activity;Z)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$activity:Landroid/app/Activity;

.field final synthetic val$silent:Z


# direct methods
.method constructor <init>(Landroid/app/Activity;Z)V
    .registers 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .prologue
    .line 64
    iput-object p1, p0, Lru/freedgi/moscow/transit/UpdateManager$2;->val$activity:Landroid/app/Activity;

    iput-boolean p2, p0, Lru/freedgi/moscow/transit/UpdateManager$2;->val$silent:Z

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .registers 5

    .prologue
    const/4 v1, 0x0

    .line 66
    .line 69
    :try_start_1
    const-string v0, "https://raw.githubusercontent.com/s0kkia/MoscowTransit/main/version.json"

    # invokes: Lru/freedgi/moscow/transit/UpdateManager;->fetchJson(Ljava/lang/String;)Lorg/json/JSONObject;
    invoke-static {v0}, Lru/freedgi/moscow/transit/UpdateManager;->access$000(Ljava/lang/String;)Lorg/json/JSONObject;
    :try_end_6
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_6} :catch_13

    move-result-object v2

    move-object v0, v1

    .line 75
    :goto_8
    iget-object v1, p0, Lru/freedgi/moscow/transit/UpdateManager$2;->val$activity:Landroid/app/Activity;

    new-instance v3, Lru/freedgi/moscow/transit/UpdateManager$2$1;

    invoke-direct {v3, p0, v2, v0}, Lru/freedgi/moscow/transit/UpdateManager$2$1;-><init>(Lru/freedgi/moscow/transit/UpdateManager$2;Lorg/json/JSONObject;Ljava/lang/String;)V

    invoke-virtual {v1, v3}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 106
    return-void

    .line 70
    :catch_13
    move-exception v0

    .line 71
    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    move-object v2, v1

    goto :goto_8
.end method
