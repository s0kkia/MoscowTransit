.class Lru/freedgi/moscow/transit/MainActivity$Bridge$1$1;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lru/freedgi/moscow/transit/MainActivity$Bridge$1;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$2:Lru/freedgi/moscow/transit/MainActivity$Bridge$1;

.field final synthetic val$fb64:Ljava/lang/String;

.field final synthetic val$ferr:Ljava/lang/String;


# direct methods
.method constructor <init>(Lru/freedgi/moscow/transit/MainActivity$Bridge$1;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 158
    iput-object p1, p0, Lru/freedgi/moscow/transit/MainActivity$Bridge$1$1;->this$2:Lru/freedgi/moscow/transit/MainActivity$Bridge$1;

    iput-object p2, p0, Lru/freedgi/moscow/transit/MainActivity$Bridge$1$1;->val$fb64:Ljava/lang/String;

    iput-object p3, p0, Lru/freedgi/moscow/transit/MainActivity$Bridge$1$1;->val$ferr:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 160
    iget-object v0, p0, Lru/freedgi/moscow/transit/MainActivity$Bridge$1$1;->val$fb64:Ljava/lang/String;

    const/4 v1, 0x0

    const-string v2, "window.onBridgeStop(\'"

    if-eqz v0, :cond_0

    .line 161
    iget-object v0, p0, Lru/freedgi/moscow/transit/MainActivity$Bridge$1$1;->this$2:Lru/freedgi/moscow/transit/MainActivity$Bridge$1;

    iget-object v0, v0, Lru/freedgi/moscow/transit/MainActivity$Bridge$1;->this$1:Lru/freedgi/moscow/transit/MainActivity$Bridge;

    iget-object v0, v0, Lru/freedgi/moscow/transit/MainActivity$Bridge;->this$0:Lru/freedgi/moscow/transit/MainActivity;

    invoke-static {v0}, Lru/freedgi/moscow/transit/MainActivity;->access$000(Lru/freedgi/moscow/transit/MainActivity;)Landroid/webkit/WebView;

    move-result-object v0

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v2, p0, Lru/freedgi/moscow/transit/MainActivity$Bridge$1$1;->this$2:Lru/freedgi/moscow/transit/MainActivity$Bridge$1;

    iget-object v2, v2, Lru/freedgi/moscow/transit/MainActivity$Bridge$1;->val$cb:Ljava/lang/String;

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, "\',\'"

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v2, p0, Lru/freedgi/moscow/transit/MainActivity$Bridge$1$1;->val$fb64:Ljava/lang/String;

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, "\',null);"

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2, v1}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    goto :goto_0

    .line 164
    :cond_0
    iget-object v0, p0, Lru/freedgi/moscow/transit/MainActivity$Bridge$1$1;->this$2:Lru/freedgi/moscow/transit/MainActivity$Bridge$1;

    iget-object v0, v0, Lru/freedgi/moscow/transit/MainActivity$Bridge$1;->this$1:Lru/freedgi/moscow/transit/MainActivity$Bridge;

    iget-object v0, v0, Lru/freedgi/moscow/transit/MainActivity$Bridge;->this$0:Lru/freedgi/moscow/transit/MainActivity;

    invoke-static {v0}, Lru/freedgi/moscow/transit/MainActivity;->access$000(Lru/freedgi/moscow/transit/MainActivity;)Landroid/webkit/WebView;

    move-result-object v0

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v2, p0, Lru/freedgi/moscow/transit/MainActivity$Bridge$1$1;->this$2:Lru/freedgi/moscow/transit/MainActivity$Bridge$1;

    iget-object v2, v2, Lru/freedgi/moscow/transit/MainActivity$Bridge$1;->val$cb:Ljava/lang/String;

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, "\',null,\'"

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v2, p0, Lru/freedgi/moscow/transit/MainActivity$Bridge$1$1;->val$ferr:Ljava/lang/String;

    .line 165
    invoke-static {v2}, Lru/freedgi/moscow/transit/MainActivity;->access$100(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, "\');"

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 164
    invoke-virtual {v0, v2, v1}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    :goto_0
    return-void
.end method
