// ------------------------------
// UPDATED LIVE CLASS PLAYER FULL VERSION
//
// This version includes basic error handling and the ability to
// attach custom HTTP headers (e.g. User‑Agent or Referer) when
// opening HLS (.m3u8) streams. It uses the media_kit package to
// play HLS, MP4 or YouTube videos and also shows how to
// subscribe to the error stream to display or log playback
// problems. For Firebase integration, it signs in anonymously
// and shows a live chat similar to YouTube.
//
// Author: ChatGPT (2025 revision)
// ------------------------------

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// media_kit
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

// YouTube extractor
import 'package:youtube_explode_dart/youtube_explode_dart.dart' hide Video;

// Firestore chat
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// PiP
import 'package:pip_view/pip_view.dart';

class LiveClassPlayer extends StatefulWidget {
  final String url;     // m3u8 / mp4 / youtube all ok
  final String title;
  final String channel;

  const LiveClassPlayer({
    super.key,
    required this.url,
    this.title = "RRB GROUP D REASONING MARATHON CLASS",
    this.channel = "Examपुर",
  });

  @override
  State<LiveClassPlayer> createState() => _LiveClassPlayerState();
}

class _LiveClassPlayerState extends State<LiveClassPlayer> {
  bool isPlayerReady = false;

  late final Player player;
  late final VideoController controller;

  bool miniMode = false; // YouTube mini-player
  bool showChat = true; // live chat bottom sheet

  bool isSubscribed = false;
  bool isLiked = false;

  // Optionally supply custom HTTP headers when opening media. Some HLS
  // providers require a Referer or User-Agent header to permit access.
  final Map<String, String>? _httpHeaders = const {
    // 'User-Agent': 'Mozilla/5.0',
    // 'Referer': 'https://examplestream.com/',
  };

  final chatRef = FirebaseFirestore.instance.collection("live_chat");
  final chatCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initPlayer();
    _ensureAnonymousLogin();
  }

  Future<void> _ensureAnonymousLogin() async {
    try {
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
    } catch (_) {}
  }

  Future<void> _initPlayer() async {
    // Ensure media_kit is initialized before creating the player.
    MediaKit.ensureInitialized();

    player = Player();
    controller = VideoController(player);

    // Listen to the error stream so that we can display or log errors.
    player.stream.error.listen((err) {
      debugPrint('Playback error: \$err');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Playback error: \$err')),
      );
    });

    final finalUrl = await _resolvePlayableUrl(widget.url);

    // Create a Media instance. Attach HTTP headers if needed.
    final media = Media(
      finalUrl,
      httpHeaders: _httpHeaders,
    );

    await player.open(media);

    setState(() {
      isPlayerReady = true;
    });
  }

  // ---------------------------
  // AUTO-DETECT VIDEO URL TYPE
  // ---------------------------
  Future<String> _resolvePlayableUrl(String url) async {
    final lower = url.toLowerCase();

    // A) HLS
    if (lower.endsWith(".m3u8")) return url;

    // B) MP4
    if (lower.endsWith(".mp4")) return url;

    // C) YouTube
    if (lower.contains("youtube.com") || lower.contains("youtu.be")) {
      final yt = YoutubeExplode();
      final manifest = await yt.videos.streamsClient.getManifest(url);
      final muxed = manifest.muxed.bestQuality;
      final direct = muxed.url.toString();
      yt.close();
      return direct;
    }

    // fallback
    return url;
  }

  @override
  Widget build(BuildContext context) {
    if (!isPlayerReady) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.red),
        ),
      );
    }

    final textTheme = GoogleFonts.interTextTheme(Theme.of(context).textTheme);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          _mainContent(context, textTheme),

          // Live chat sheet (YouTube style)
          if (showChat) _liveChatSheet(context, textTheme),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // MAIN CONTENT (Video + details + actions)
  // ---------------------------------------------------------
  Widget _mainContent(BuildContext context, TextTheme textTheme) {
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        // drag down in scroll => mini mode
        if (n is ScrollUpdateNotification) {
          if (n.metrics.pixels < -20 && !miniMode) {
            setState(() => miniMode = true);
          }
        }
        return false;
      },
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ---------------- Video Area ----------------
          SliverToBoxAdapter(
            child: GestureDetector(
              onVerticalDragUpdate: (d) {
                if (d.delta.dy > 6 && !miniMode) {
                  setState(() => miniMode = true);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: miniMode ? 180 : null,
                child: miniMode
                    ? _miniPlayer(textTheme)
                    : _fullVideoPlayer(textTheme),
              ),
            ),
          ),

          // ---------------- DETAILS ----------------
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Text(
                        "1.5K watching",
                        style: TextStyle(
                          color: Colors.grey.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        "Started 3h ago",
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        "#rrbgroupd",
                        style: TextStyle(
                          color: Colors.grey.shade900,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.more_vert, color: Colors.grey.shade700),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Channel row
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.grey.shade300,
                        child: const Icon(
                          Icons.school_outlined,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.channel,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            "13.4M subscribers",
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () =>
                            setState(() => isSubscribed = !isSubscribed),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSubscribed
                                ? Colors.grey.shade300
                                : Colors.black,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Text(
                            isSubscribed ? "Subscribed" : "Subscribe",
                            style: TextStyle(
                              color:
                              isSubscribed ? Colors.black : Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Actions row
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _actionButton(
                          icon: isLiked
                              ? Icons.thumb_up
                              : Icons.thumb_up_outlined,
                          label: "2.7K",
                          onTap: () =>
                              setState(() => isLiked = !isLiked),
                        ),
                        _actionButton(
                          icon: Icons.thumb_down_outlined,
                          label: "",
                        ),
                        _actionButton(
                          icon: Icons.share_outlined,
                          label: "Share",
                        ),
                        _actionButton(
                          icon: Icons.shopping_bag_outlined,
                          label: "Shop",
                        ),
                        _actionButton(
                          icon: Icons.flag_outlined,
                          label: "Report",
                        ),
                        _actionButton(
                          icon: Icons.bookmark_border,
                          label: "Save",
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                  const Divider(),

                  // Live chat open tile (if closed)
                  if (!showChat)
                    GestureDetector(
                      onTap: () => setState(() => showChat = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.chat_bubble_outline, size: 20),
                            const SizedBox(width: 10),
                            Text(
                              "Live chat",
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            const Icon(Icons.keyboard_arrow_up),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 18),

                  Text(
                    "Tagged products",
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),

                  SizedBox(
                    height: 140,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 3,
                      separatorBuilder: (_, __) =>
                      const SizedBox(width: 10),
                      itemBuilder: (context, i) => _productCard(i),
                    ),
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // FULL VIDEO PLAYER (media_kit)
  // ---------------------------------------------------------
  Widget _fullVideoPlayer(TextTheme textTheme) {
    return AspectRatio(
      aspectRatio: 16 / 11,
      child: Stack(
        children: [
          Video(
            controller: controller,
            fit: BoxFit.cover,
            controls: (state) => _youtubeControls(state),
          ),

          // top gradient for readability
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black54,
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black54
                    ],
                  ),
                ),
              ),
            ),
          ),

          // LIVE badge
          Positioned(
            left: 10,
            top: 10,
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                "LIVE",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),

          // top-right icons
          Positioned(
            right: 8,
            top: 8,
            child: Row(
              children: [
                _tinyGlassIcon(Icons.settings_outlined),
                const SizedBox(width: 6),
                _tinyGlassIcon(Icons.cast),
                const SizedBox(width: 6),
                _tinyGlassIcon(Icons.fullscreen, onTap: _openFullscreen),
              ],
            ),
          ),
        ],
      ),
    );
  }
  // ---------------------------------------------------------
  // MINI PLAYER (YouTube Small Floating Window)
  // ---------------------------------------------------------
  Widget _miniPlayer(TextTheme textTheme) {
    return Stack(
      children: [
        Align(
          alignment: Alignment.bottomRight,
          child: Container(
            width: 220,
            height: 120,
            margin: const EdgeInsets.only(right: 12, bottom: 12),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  blurRadius: 12,
                  color: Colors.black.withOpacity(0.25),
                  offset: const Offset(0, 6),
                )
              ],
            ),
            child: Video(
              controller: controller,
              fit: BoxFit.cover,
              controls: (state) => const SizedBox(), // no controls in mini player
            ),
          ),
        ),

        // Restore to full player
        Positioned(
          right: 18,
          bottom: 140,
          child: GestureDetector(
            onTap: () => setState(() => miniMode = false),
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(Icons.open_in_full,
                  color: Colors.white, size: 18),
            ),
          ),
        ),

        // Close mini player
        Positioned(
          right: 18,
          bottom: 20,
          child: GestureDetector(
            onTap: () => setState(() => miniMode = false),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------
  // FULLSCREEN PLAYER PAGE
  // ---------------------------------------------------------
  void _openFullscreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: Video(
                    controller: controller,
                    fit: BoxFit.contain,
                    controls: (state) => _youtubeControls(state),
                  ),
                ),

                // Back button
                Positioned(
                  left: 10,
                  top: 10,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),

                // PiP button
                Positioned(
                  right: 10,
                  top: 10,
                  child: IconButton(
                    icon: const Icon(Icons.picture_in_picture_alt,
                        color: Colors.white, size: 26),
                    onPressed: () {
                      // PiPView.of(context)?.presentBelow(const SizedBox());
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // YOUTUBE-STYLE CUSTOM CONTROLS
  // ---------------------------------------------------------
  Widget _youtubeControls(VideoState state) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Play / Pause button (center big)
          Center(
            child: IconButton(
              iconSize: 70,
              color: Colors.white,
              onPressed: () =>
                  state.widget.controller.player.playOrPause(),
              icon: StreamBuilder<bool>(
                stream: state.widget.controller.player.stream.playing,
                builder: (context, snap) {
                  final playing = snap.data ?? false;
                  return Icon(
                    playing
                        ? Icons.pause_circle_filled
                        : Icons.play_circle_filled,
                  );
                },
              ),
            ),
          ),

          // Bottom scrub bar
          Positioned(
            left: 12,
            right: 12,
            bottom: 10,
            child: Column(
              children: [
                StreamBuilder<Duration>(
                  stream: state.widget.controller.player.stream.position,
                  builder: (context, posSnap) {
                    final position = posSnap.data ?? Duration.zero;
                    final duration =
                        state.widget.controller.player.state.duration ??
                            Duration.zero;

                    double value = 0;
                    if (duration.inMilliseconds > 0) {
                      value = position.inMilliseconds /
                          duration.inMilliseconds;
                    }

                    return Slider(
                      activeColor: Colors.redAccent,
                      inactiveColor: Colors.white38,
                      value: value.clamp(0, 1),
                      onChanged: (v) {
                        final seekTo = duration * v;
                        state.widget.controller.player.seek(seekTo);
                      },
                    );
                  },
                ),

                // time row
                Row(
                  children: [
                    StreamBuilder<Duration>(
                      stream: state.widget.controller.player.stream.position,
                      builder: (context, snap) {
                        final p = snap.data ?? Duration.zero;
                        return Text(
                          _formatDuration(p),
                          style: const TextStyle(color: Colors.white),
                        );
                      },
                    ),
                    const Spacer(),
                    StreamBuilder<Duration?>(
                      stream: state.widget.controller.player.stream.duration,
                      builder: (context, snap) {
                        final d = snap.data ?? Duration.zero;
                        return Text(
                          _formatDuration(d),
                          style: const TextStyle(color: Colors.white),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Buffering indicator
          Positioned.fill(
            child: StreamBuilder<bool>(
              stream: state.widget.controller.player.stream.buffering,
              builder: (context, snap) {
                final buffering = snap.data ?? false;
                if (!buffering) return const SizedBox();
                return const Center(
                  child: CircularProgressIndicator(
                      color: Colors.white),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.inHours;
    final m = two(d.inMinutes.remainder(60));
    final s = two(d.inSeconds.remainder(60));
    return h > 0 ? "\$h:\$m:\$s" : "\$m:\$s";
  }
  // ---------------------------------------------------------
  // FIREBASE LIVE CHAT - YOUTUBE STYLE DRAGGABLE SHEET
  // ---------------------------------------------------------
  Widget _liveChatSheet(BuildContext context, TextTheme textTheme) {
    return DraggableScrollableSheet(
      initialChildSize: 0.42,
      minChildSize: 0.20,
      maxChildSize: 0.90,
      builder: (context, scroll) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                blurRadius: 10,
                color: Colors.black26,
                offset: Offset(0, -3),
              )
            ],
          ),
          child: Column(
            children: [
              // drag handle
              Container(
                width: 40,
                height: 6,
                margin: const EdgeInsets.only(top: 10, bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              // Header row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    const Text(
                      "Live chat",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        "Top messages",
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => setState(() => showChat = false),
                      child: const Icon(Icons.close, size: 22),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Live messages list
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: chatRef.orderBy("time", descending: true).snapshots(),
                  builder: (context, snap) {
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final docs = snap.data!.docs;

                    return ListView.builder(
                      reverse: true,
                      controller: scroll,
                      padding: const EdgeInsets.all(12),
                      itemCount: docs.length,
                      itemBuilder: (context, i) {
                        final d = docs[i].data() as Map<String, dynamic>;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              // avatar
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.grey.shade300,
                                child: Text(
                                  (d["name"] ?? "U")
                                      .toString()
                                      .substring(0, 1)
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),

                              // message bubble
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: const TextStyle(color: Colors.black),
                                    children: [
                                      // TextSpan(
                                      //   text: "\${d["name"] ?? "User"}  ",
                                      //   style: const TextStyle(
                                      //     fontWeight: FontWeight.w700,
                                      //     fontSize: 13,
                                      //   ),
                                      // ),
                                      TextSpan(
                                        text: d["msg"] ?? "",
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // Send message row
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: TextField(
                          controller: chatCtrl,
                          decoration: const InputDecoration(
                            hintText: "Say something...",
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Send button
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.black,
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.white),
                        onPressed: _sendMessage,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // send message function
  Future<void> _sendMessage() async {
    final msg = chatCtrl.text.trim();
    if (msg.isEmpty) return;

    chatCtrl.clear();

    await chatRef.add({
      "name": "User",
      "msg": msg,
      "time": FieldValue.serverTimestamp(),
    });
  }
  // ---------------------------------------------------------
  // COMMON WIDGETS & HELPERS
  // ---------------------------------------------------------
  Widget _actionButton({
    required IconData icon,
    required String label,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18),
              if (label.isNotEmpty) ...[
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Small frosted icon box (top-right)
  Widget _tinyGlassIcon(IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            padding: const EdgeInsets.all(6),
            color: Colors.black26,
            child: Icon(icon, color: Colors.white, size: 18),
          ),
        ),
      ),
    );
  }

  // product card for bottom list
  Widget _productCard(int index) {
    return Container(
      width: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: const Icon(Icons.menu_book,
                  size: 40, color: Colors.black87),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Reasoning Book",
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 4),
                const Text(
                  "₹135.00",
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// HOW TO USE THIS UNIVERSAL PLAYER
// ---------------------------------------------------------

// Example: HLS Live Stream
// ---------------------------------
void openLiveHLS(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const LiveClassPlayer(
        url: "https://yourserver.com/live/stream.m3u8",
        title: "LIVE Reasoning Marathon",
        channel: "Examपुर",
      ),
    ),
  );
}

// Example: MP4 Video
// ---------------------------------
void openMP4(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const LiveClassPlayer(
        url: "https://yourserver.com/videos/lecture.mp4",
        title: "Recorded Lecture - Reasoning",
        channel: "Examपुर",
      ),
    ),
  );
}

// Example: YouTube URL
// ---------------------------------
void openYouTube(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const LiveClassPlayer(
        url: "https://www.youtube.com/watch?v=ysz5S6PUM-U",
        title: "YouTube Live Class",
        channel: "Examपुर",
      ),
    ),
  );
}

// ---------------------------------------------------------
// OPTIONAL: DEMO HOME SCREEN FOR TESTING
// ---------------------------------------------------------

class DemoPlayerLauncher extends StatelessWidget {
  const DemoPlayerLauncher({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("LiveClassPlayer Demo"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () => openLiveHLS(context),
              child: const Text("Play HLS (.m3u8)"),
            ),
            ElevatedButton(
              onPressed: () => openMP4(context),
              child: const Text("Play MP4"),
            ),
            ElevatedButton(
              onPressed: () => openYouTube(context),
              child: const Text("Play YouTube URL"),
            ),
          ],
        ),
      ),
    );
  }
}