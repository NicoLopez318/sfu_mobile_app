import 'package:flutter/foundation.dart';

import 'api.dart';

class Member {
  Member(this.name, this.role, {this.moderator = false});
  final String name, role;
  final bool moderator;
}

class Post {
  Post(
    this.author,
    this.text, {
    this.organization = false,
    this.image,
    this.kudos = 0,
    this.artwork,
    this.commentCount = 0,
    this.comments = const [],
  });
  final String author, text;
  final bool organization;
  final Attachment? image;
  final String? artwork;
  final int commentCount;
  int kudos;
  bool liked = false;
  final List<String> comments;
}

class Event {
  Event(
    this.title,
    this.date,
    this.time,
    this.venue,
    this.points,
    this.description, {
    this.status = 'Published',
    this.artwork,
  });
  final String title, time, venue, description;
  final DateTime date;
  final int points;
  final String status;
  final String? artwork;
}

class Proposal {
  Proposal({
    required this.title,
    required this.description,
    required this.venue,
    required this.participants,
    this.date,
    required this.status,
    required this.submitter,
  });
  final String title, description, venue, participants, status, submitter;
  final DateTime? date;
}

class Achievement {
  Achievement(
    this.title,
    this.description,
    this.venue,
    this.award,
    this.date, {
    this.status = 'Under review',
    this.document,
    this.artwork,
    this.author = '',
  });
  final String title, description, venue, award, author;
  final DateTime date;
  final DateTime submitted = DateTime.now();
  final Attachment? document;
  final String? artwork;
  String status;
  late final Post socialPost = Post(
    author,
    description,
    artwork: artwork,
    kudos: 192,
    commentCount: 2,
  );
}

class Attachment {
  Attachment({required this.name, required this.path});
  final String name, path;
}

class AppState extends ChangeNotifier {
  String name = '';
  String previewRole = 'Student';
  bool get president => previewRole == 'President';
  bool get canPropose =>
      previewRole == 'Moderator' ||
      (president && members.isNotEmpty && members.first.moderator);
  List<Member> members = [];
  List<Post> posts = [];
  List<Event> events = [];
  List<Proposal> proposals = [];
  List<Achievement> achievements = [];
  List<bool> notifications = [];
  /// Data fetched from the backend API.
  UserProfile? profile;
  List<MobileEvent> remoteEvents = const [];
  List<MobileOrganization> remoteOrganizations = const [];
  List<LeaderboardEntry> remoteLeaderboard = const [];
  List<MobilePost> remotePosts = const [];
  List<MobileMember> remoteMembers = const [];
  List<MobileProposal> remoteProposals = const [];
  List<MobileAnnouncement> remoteAnnouncements = const [];
  List<MobileAchievement> remoteAchievements = const [];
  bool loaded = false;
  String? loadError;

  Future<void> load() async {
    if (loaded) return;
    final profileResult = await api.profile();
    if (!profileResult.ok) {
      loadError = profileResult.error ?? 'Unable to load profile.';
      loaded = true;
      notifyListeners();
      return;
    }
    profile = profileResult;
    name = profileResult.name ?? name;
    previewRole = profileResult.role ?? previewRole;

    final eventsResult = await api.events();
    if (eventsResult.ok) {
      remoteEvents = eventsResult.events ?? const [];
      events = remoteEvents.map((e) {
        final date = e.startsAt;
        final time = date != null
            ? '${date.hour % 12 == 0 ? 12 : date.hour % 12}:${date.minute.toString().padLeft(2, '0')} ${date.hour < 12 ? 'AM' : 'PM'}'
            : '8:00 AM';
        return Event(
          e.title,
          date ?? DateTime.now(),
          time,
          e.venue,
          e.points,
          e.description,
        );
      }).toList();
    }

    final orgsResult = await api.organizations();
    if (orgsResult.ok) {
      remoteOrganizations = orgsResult.organizations ?? const [];
    }

    final lbResult = await api.leaderboard();
    if (lbResult.ok) {
      remoteLeaderboard = lbResult.leaders ?? const [];
    }

    final postsResult = await api.posts();
    if (postsResult.ok) {
      remotePosts = postsResult.posts ?? const [];
      posts = remotePosts.map((p) => Post(
        p.author,
        p.text,
        organization: p.organization,
        image: p.image != null ? Attachment(name: 'post-${p.id}', path: p.image!) : null,
        kudos: p.kudos,
        commentCount: p.commentCount,
        artwork: p.createdAt != null ? 'post-${p.id}' : null,
        comments: p.comments,
      )).toList();
    }

    final membersResult = await api.members();
    if (membersResult.ok) {
      remoteMembers = membersResult.members ?? const [];
      members = remoteMembers.map((m) => Member(m.name, m.role, moderator: m.moderator)).toList();
    }

    final proposalsResult = await api.proposals();
    if (proposalsResult.ok) {
      remoteProposals = proposalsResult.proposals ?? const [];
      proposals = remoteProposals.map((p) => Proposal(
        title: p.title,
        description: p.description,
        venue: p.venue,
        participants: p.participants,
        date: p.date,
        status: p.status,
        submitter: p.submitter,
      )).toList();
    }

    final announcementsResult = await api.announcements();
    if (announcementsResult.ok) {
      remoteAnnouncements = announcementsResult.announcements ?? const [];
      notifications = List.filled(remoteAnnouncements.length, true);
    }

    final achievementsResult = await api.achievements();
    if (achievementsResult.ok) {
      remoteAchievements = achievementsResult.achievements ?? const [];
      achievements = remoteAchievements.map((a) => Achievement(
        a.title,
        a.description,
        a.venue,
        a.award,
        a.date ?? DateTime.now(),
        status: a.status,
        artwork: a.status == 'Approved' ? 'achievement-${a.id}' : null,
        author: profile?.name ?? name,
      )).toList();
    }

    loaded = true;
    notifyListeners();
  }

  void update() => notifyListeners();
}

String dateLabel(DateTime value) =>
    '${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][value.month - 1]} ${value.day}, ${value.year}';
String clockLabel(DateTime value) =>
    '${value.hour % 12 == 0 ? 12 : value.hour % 12}:${value.minute.toString().padLeft(2, '0')} ${value.hour < 12 ? 'AM' : 'PM'}';

int levelFromXp(int xp) {
  if (xp >= 4000) return 4;
  if (xp >= 2500) return 3;
  if (xp >= 1000) return 2;
  return 1;
}
