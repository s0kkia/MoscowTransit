.class public Lru/freedgi/moscow/transit/MainActivity$Bridge;
.super Ljava/lang/Object;
.source "MainActivity.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lru/freedgi/moscow/transit/MainActivity;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1
    name = "Bridge"
.end annotation


# instance fields
.field final synthetic this$0:Lru/freedgi/moscow/transit/MainActivity;


# direct methods
.method public constructor <init>(Lru/freedgi/moscow/transit/MainActivity;)V
    .locals 0

    .line 101
    iput-object p1, p0, Lru/freedgi/moscow/transit/MainActivity$Bridge;->this$0:Lru/freedgi/moscow/transit/MainActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private fetchUrl(Ljava/lang/String;Ljava/lang/String;)V
    .locals 2

    .line 128
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lru/freedgi/moscow/transit/MainActivity$Bridge$1;

    invoke-direct {v1, p0, p1, p2}, Lru/freedgi/moscow/transit/MainActivity$Bridge$1;-><init>(Lru/freedgi/moscow/transit/MainActivity$Bridge;Ljava/lang/String;Ljava/lang/String;)V

    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 170
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void
.end method


# virtual methods
.method public fetchRoute(Ljava/lang/String;Ljava/lang/String;)V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 124
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "https://api.moscowapp.mos.ru/v8.2/route_v3/"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1, p2}, Lru/freedgi/moscow/transit/MainActivity$Bridge;->fetchUrl(Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method public fetchStop(Ljava/lang/String;Ljava/lang/String;)V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 119
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "https://api.moscowapp.mos.ru/v8.2/stop_v2/"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1, p2}, Lru/freedgi/moscow/transit/MainActivity$Bridge;->fetchUrl(Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method public checkUpdate()V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 117
    iget-object v0, p0, Lru/freedgi/moscow/transit/MainActivity$Bridge;->this$0:Lru/freedgi/moscow/transit/MainActivity;

    const/4 v1, 0x0

    invoke-static {v0, v1}, Lru/freedgi/moscow/transit/UpdateManager;->checkForUpdates(Landroid/app/Activity;Z)V

    return-void
.end method

.method public getStops()Ljava/lang/String;
    .locals 5
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 105
    :try_start_0
    iget-object v0, p0, Lru/freedgi/moscow/transit/MainActivity$Bridge;->this$0:Lru/freedgi/moscow/transit/MainActivity;

    invoke-virtual {v0}, Lru/freedgi/moscow/transit/MainActivity;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v0

    const-string v1, "data/stops.json"

    invoke-virtual {v0, v1}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object v0

    .line 106
    new-instance v1, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v1}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 v2, 0x2000

    .line 107
    new-array v2, v2, [B

    .line 109
    :goto_0
    invoke-virtual {v0, v2}, Ljava/io/InputStream;->read([B)I

    move-result v3

    const/4 v4, -0x1

    if-eq v3, v4, :cond_0

    const/4 v4, 0x0

    invoke-virtual {v1, v2, v4, v3}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_0

    .line 110
    :cond_0
    invoke-virtual {v0}, Ljava/io/InputStream;->close()V

    .line 111
    new-instance v0, Ljava/lang/String;

    invoke-virtual {v1}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v1

    sget-object v2, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v0, v1, v2}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object v0

    .line 113
    :catch_0
    const-string v0, "[]"

    return-object v0
.end method
