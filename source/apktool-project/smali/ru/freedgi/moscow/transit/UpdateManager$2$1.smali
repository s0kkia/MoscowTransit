.class Lru/freedgi/moscow/transit/UpdateManager$2$1;
.super Ljava/lang/Object;
.source "UpdateManager.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lru/freedgi/moscow/transit/UpdateManager$2;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lru/freedgi/moscow/transit/UpdateManager$2;

.field final synthetic val$err:Ljava/lang/String;

.field final synthetic val$obj:Lorg/json/JSONObject;


# direct methods
.method constructor <init>(Lru/freedgi/moscow/transit/UpdateManager$2;Lorg/json/JSONObject;Ljava/lang/String;)V
    .registers 4
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .prologue
    .line 75
    iput-object p1, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->this$0:Lru/freedgi/moscow/transit/UpdateManager$2;

    iput-object p2, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->val$obj:Lorg/json/JSONObject;

    iput-object p3, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->val$err:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .registers 7

    .prologue
    .line 77
    iget-object v0, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->this$0:Lru/freedgi/moscow/transit/UpdateManager$2;

    iget-object v0, v0, Lru/freedgi/moscow/transit/UpdateManager$2;->val$activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->isFinishing()Z

    move-result v0

    if-eqz v0, :cond_b

    .line 104
    :cond_a
    :goto_a
    return-void

    .line 80
    :cond_b
    iget-object v0, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->val$obj:Lorg/json/JSONObject;

    if-nez v0, :cond_4c

    .line 81
    iget-object v0, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->this$0:Lru/freedgi/moscow/transit/UpdateManager$2;

    iget-boolean v0, v0, Lru/freedgi/moscow/transit/UpdateManager$2;->val$silent:Z

    if-nez v0, :cond_a

    .line 82
    iget-object v0, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->this$0:Lru/freedgi/moscow/transit/UpdateManager$2;

    iget-object v1, v0, Lru/freedgi/moscow/transit/UpdateManager$2;->val$activity:Landroid/app/Activity;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u041d\u0435 \u0443\u0434\u0430\u043b\u043e\u0441\u044c \u043f\u0440\u043e\u0432\u0435\u0440\u0438\u0442\u044c \u043e\u0431\u043d\u043e\u0432\u043b\u0435\u043d\u0438\u044f"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    .line 83
    iget-object v0, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->val$err:Ljava/lang/String;

    if-eqz v0, :cond_49

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, ": "

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v3, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->val$err:Ljava/lang/String;

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    :goto_3d
    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 82
    # invokes: Lru/freedgi/moscow/transit/UpdateManager;->toast(Landroid/content/Context;Ljava/lang/String;)V
    invoke-static {v1, v0}, Lru/freedgi/moscow/transit/UpdateManager;->access$100(Landroid/content/Context;Ljava/lang/String;)V

    goto :goto_a

    .line 83
    :cond_49
    const-string v0, ""

    goto :goto_3d

    .line 88
    :cond_4c
    :try_start_4c
    iget-object v0, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->val$obj:Lorg/json/JSONObject;

    const-string v1, "versionCode"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v0

    .line 89
    iget-object v1, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->val$obj:Lorg/json/JSONObject;

    const-string v2, "versionName"

    iget-object v3, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->val$obj:Lorg/json/JSONObject;

    const-string v4, "version"

    const-string v5, ""

    .line 90
    invoke-virtual {v3, v4, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 89
    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 91
    iget-object v2, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->val$obj:Lorg/json/JSONObject;

    const-string v3, "url"

    const-string v4, ""

    invoke-virtual {v2, v3, v4}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 92
    iget-object v3, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->val$obj:Lorg/json/JSONObject;

    const-string v4, "changelog"

    const-string v5, ""

    invoke-virtual {v3, v4, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 93
    iget-object v4, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->this$0:Lru/freedgi/moscow/transit/UpdateManager$2;

    iget-object v4, v4, Lru/freedgi/moscow/transit/UpdateManager$2;->val$activity:Landroid/app/Activity;

    # invokes: Lru/freedgi/moscow/transit/UpdateManager;->currentVersionCode(Landroid/content/Context;)I
    invoke-static {v4}, Lru/freedgi/moscow/transit/UpdateManager;->access$200(Landroid/content/Context;)I

    move-result v4

    .line 94
    if-le v0, v4, :cond_bb

    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v0

    if-lez v0, :cond_bb

    .line 95
    iget-object v0, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->this$0:Lru/freedgi/moscow/transit/UpdateManager$2;

    iget-object v0, v0, Lru/freedgi/moscow/transit/UpdateManager$2;->val$activity:Landroid/app/Activity;

    # invokes: Lru/freedgi/moscow/transit/UpdateManager;->showUpdateDialog(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    invoke-static {v0, v1, v3, v2}, Lru/freedgi/moscow/transit/UpdateManager;->access$300(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    :try_end_92
    .catch Ljava/lang/Exception; {:try_start_4c .. :try_end_92} :catch_94

    goto/16 :goto_a

    .line 99
    :catch_94
    move-exception v0

    .line 100
    iget-object v1, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->this$0:Lru/freedgi/moscow/transit/UpdateManager$2;

    iget-boolean v1, v1, Lru/freedgi/moscow/transit/UpdateManager$2;->val$silent:Z

    if-nez v1, :cond_a

    .line 101
    iget-object v1, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->this$0:Lru/freedgi/moscow/transit/UpdateManager$2;

    iget-object v1, v1, Lru/freedgi/moscow/transit/UpdateManager$2;->val$activity:Landroid/app/Activity;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "\u041e\u0448\u0438\u0431\u043a\u0430 \u043f\u0440\u043e\u0432\u0435\u0440\u043a\u0438 \u043e\u0431\u043d\u043e\u0432\u043b\u0435\u043d\u0438\u044f: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    # invokes: Lru/freedgi/moscow/transit/UpdateManager;->toast(Landroid/content/Context;Ljava/lang/String;)V
    invoke-static {v1, v0}, Lru/freedgi/moscow/transit/UpdateManager;->access$100(Landroid/content/Context;Ljava/lang/String;)V

    goto/16 :goto_a

    .line 96
    :cond_bb
    :try_start_bb
    iget-object v0, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->this$0:Lru/freedgi/moscow/transit/UpdateManager$2;

    iget-boolean v0, v0, Lru/freedgi/moscow/transit/UpdateManager$2;->val$silent:Z

    if-nez v0, :cond_a

    .line 97
    iget-object v0, p0, Lru/freedgi/moscow/transit/UpdateManager$2$1;->this$0:Lru/freedgi/moscow/transit/UpdateManager$2;

    iget-object v0, v0, Lru/freedgi/moscow/transit/UpdateManager$2;->val$activity:Landroid/app/Activity;

    const-string v1, "\u0423 \u0432\u0430\u0441 \u043f\u043e\u0441\u043b\u0435\u0434\u043d\u044f\u044f \u0432\u0435\u0440\u0441\u0438\u044f 3.0"

    # invokes: Lru/freedgi/moscow/transit/UpdateManager;->toast(Landroid/content/Context;Ljava/lang/String;)V
    invoke-static {v0, v1}, Lru/freedgi/moscow/transit/UpdateManager;->access$100(Landroid/content/Context;Ljava/lang/String;)V
    :try_end_ca
    .catch Ljava/lang/Exception; {:try_start_bb .. :try_end_ca} :catch_94

    goto/16 :goto_a
.end method
