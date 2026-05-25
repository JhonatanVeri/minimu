// =============================================================================
// Archivo      : lib/features/student/presentation/screens/e_foro_screen.dart
// Descripción  : Pantalla de foro académico para el estudiante. Permite
//                seleccionar un curso, ver los hilos de discusión existentes
//                y crear nuevas publicaciones.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, auth_provider, student_repository,
//                teacher_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../data/student_repository.dart';
import '../../../teacher/data/teacher_repository.dart'
    show Course, ForumThread, ForumPost;

// ── Courses state/cubit ───────────────────────────────────────────────────────
sealed class _EForoCoursesState {}
class _EForoCoursesLoading extends _EForoCoursesState {}
class _EForoCoursesLoaded extends _EForoCoursesState {
  final List<Course> courses;
  _EForoCoursesLoaded(this.courses);
}
class _EForoCoursesError extends _EForoCoursesState {
  final String msg;
  _EForoCoursesError(this.msg);
}

class _EForoCoursesCubit extends Cubit<_EForoCoursesState> {
  final String userId;
  _EForoCoursesCubit(this.userId) : super(_EForoCoursesLoading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final courses = await studentRepository.getEnrolledCourses(userId);
      emit(_EForoCoursesLoaded(courses));
    } catch (e) {
      emit(_EForoCoursesError(e.toString()));
    }
  }
}

// ── Threads state/cubit ───────────────────────────────────────────────────────
sealed class _EForoThreadsState {}
class _EForoThreadsLoading extends _EForoThreadsState {}
class _EForoThreadsLoaded extends _EForoThreadsState {
  final List<ForumThread> threads;
  _EForoThreadsLoaded(this.threads);
}
class _EForoThreadsError extends _EForoThreadsState {
  final String msg;
  _EForoThreadsError(this.msg);
}

class _EForoThreadsCubit extends Cubit<_EForoThreadsState> {
  final String courseId;
  _EForoThreadsCubit(this.courseId) : super(_EForoThreadsLoading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final threads = await studentRepository.getForumThreads(courseId);
      emit(_EForoThreadsLoaded(threads));
    } catch (e) {
      emit(_EForoThreadsError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_EForoThreadsLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class EForoScreen extends StatefulWidget {
  const EForoScreen({super.key});

  @override
  State<EForoScreen> createState() => _EForoScreenState();
}

class _EForoScreenState extends State<EForoScreen> {
  late final _EForoCoursesCubit _coursesCubit;
  _EForoThreadsCubit? _threadsCubit;
  String? _courseId;

  @override
  void initState() {
    super.initState();
    final userId =
        (context.read<AuthCubit>().state as AuthAuthenticated?)
                ?.user
                .id ??
            '';
    _coursesCubit = _EForoCoursesCubit(userId);
  }

  @override
  void dispose() {
    _coursesCubit.close();
    _threadsCubit?.close();
    super.dispose();
  }

  void _selectCourse(String courseId) {
    _threadsCubit?.close();
    setState(() {
      _courseId = courseId;
      _threadsCubit = _EForoThreadsCubit(courseId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Foro',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen)),
                const Text('Discusión de cursos',
                    style: TextStyle(
                        color: AppColors.textMuted, fontSize: 13)),
                const SizedBox(height: 16),
              ],
            ),
          ),
          BlocBuilder<_EForoCoursesCubit, _EForoCoursesState>(
            bloc: _coursesCubit,
            builder: (context, state) {
              if (state is _EForoCoursesLoading) {
                return const SizedBox(
                    height: 40,
                    child: Center(
                        child: CircularProgressIndicator(
                            strokeWidth: 2)));
              }
              if (state is _EForoCoursesError) {
                return Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(state.msg,
                        style: TextStyle(
                            color: Colors.red.shade600,
                            fontSize: 12)));
              }
              final courses = (state as _EForoCoursesLoaded).courses;
              if (_courseId == null && courses.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _selectCourse(courses.first.id);
                });
              }
              return SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: courses.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final c = courses[i];
                    final selected = _courseId == c.id;
                    return ChoiceChip(
                      label: Text(
                          '${c.subjectName} · ${c.groupName}',
                          style: TextStyle(
                              fontSize: 12,
                              color: selected
                                  ? Colors.white
                                  : AppColors.darkGreen,
                              fontWeight: FontWeight.w500)),
                      selected: selected,
                      selectedColor: AppColors.mediumGreen,
                      backgroundColor: Colors.white,
                      onSelected: (_) => _selectCourse(c.id),
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _courseId == null || _threadsCubit == null
                ? const Center(
                    child: Text('Selecciona un curso',
                        style:
                            TextStyle(color: AppColors.textMuted)))
                : BlocProvider.value(
                    value: _threadsCubit!,
                    child: _EThreadList(
                      onTapThread: (thread) => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                            builder: (_) =>
                                _EThreadDetailPage(thread: thread)),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Thread List ───────────────────────────────────────────────────────────────
class _EThreadList extends StatelessWidget {
  final void Function(ForumThread thread) onTapThread;
  const _EThreadList({required this.onTapThread});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<_EForoThreadsCubit, _EForoThreadsState>(
      builder: (context, state) {
        if (state is _EForoThreadsLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is _EForoThreadsError) {
          return Center(child: Text(state.msg));
        }
        final threads = (state as _EForoThreadsLoaded).threads;
        return RefreshIndicator(
          onRefresh: () =>
              context.read<_EForoThreadsCubit>().reload(),
          child: threads.isEmpty
              ? _empty()
              : ListView.builder(
                  padding:
                      const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: threads.length,
                  itemBuilder: (_, i) => _EThreadCard(
                    thread: threads[i],
                    onTap: () => onTapThread(threads[i]),
                  ),
                ),
        );
      },
    );
  }

  Widget _empty() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.forum_outlined,
                size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            const Text('Sin hilos en este curso',
                style: TextStyle(color: AppColors.textMuted)),
          ],
        ),
      );
}

// ── Thread Card ───────────────────────────────────────────────────────────────
class _EThreadCard extends StatelessWidget {
  final ForumThread thread;
  final VoidCallback onTap;
  const _EThreadCard({required this.thread, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: thread.authorIsTeacher
                        ? AppColors.mediumGreen.withAlpha(30)
                        : AppColors.gold.withAlpha(30),
                    child: Text(
                      thread.authorName.isNotEmpty
                          ? thread.authorName[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: thread.authorIsTeacher
                              ? AppColors.mediumGreen
                              : AppColors.gold),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(thread.title,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14)),
                        Text(thread.authorName,
                            style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.chat_bubble_outline,
                              size: 12,
                              color: AppColors.textMuted),
                          const SizedBox(width: 4),
                          Text('${thread.postCount}',
                              style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        thread.createdAt.length > 10
                            ? thread.createdAt.substring(0, 10)
                            : thread.createdAt,
                        style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
              if (thread.body.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(thread.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 12)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Thread Detail Page ────────────────────────────────────────────────────────
class _EThreadDetailPage extends StatefulWidget {
  final ForumThread thread;
  const _EThreadDetailPage({required this.thread});

  @override
  State<_EThreadDetailPage> createState() => _EThreadDetailPageState();
}

class _EThreadDetailPageState extends State<_EThreadDetailPage> {
  final _postCtrl = TextEditingController();
  bool _posting = false;
  List<ForumPost> _posts = [];
  bool _loadingPosts = true;
  String? _postsError;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  @override
  void dispose() {
    _postCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPosts() async {
    setState(() {
      _loadingPosts = true;
      _postsError = null;
    });
    try {
      final posts =
          await studentRepository.getForumPosts(widget.thread.id);
      setState(() {
        _posts = posts;
        _loadingPosts = false;
      });
    } catch (e) {
      setState(() {
        _postsError = e.toString();
        _loadingPosts = false;
      });
    }
  }

  Future<void> _postReply() async {
    if (_postCtrl.text.trim().isEmpty) return;
    setState(() => _posting = true);
    try {
      final post = await studentRepository.createForumPost(
          widget.thread.id, _postCtrl.text.trim());
      _postCtrl.clear();
      setState(() {
        _posts.add(post);
        _posting = false;
      });
    } catch (e) {
      setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        title: Text(widget.thread.title,
            style: const TextStyle(
                fontWeight: FontWeight.w700, fontSize: 15)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.darkGreen,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadPosts,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _EPostBubble(
                    authorName: widget.thread.authorName,
                    isTeacher: widget.thread.authorIsTeacher,
                    body: widget.thread.body,
                    createdAt: widget.thread.createdAt,
                    isOriginal: true,
                  ),
                  const SizedBox(height: 8),
                  if (_loadingPosts)
                    const Center(
                        child: Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(
                                strokeWidth: 2)))
                  else if (_postsError != null)
                    Center(
                        child: Text(_postsError!,
                            style:
                                const TextStyle(color: Colors.red)))
                  else
                    ..._posts.map((p) => _EPostBubble(
                          authorName: p.authorName,
                          isTeacher: p.authorIsTeacher,
                          body: p.body,
                          createdAt: p.createdAt,
                          isOriginal: false,
                        )),
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 8,
              top: 8,
              bottom: MediaQuery.of(context).viewInsets.bottom + 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withAlpha(10),
                    blurRadius: 8,
                    offset: const Offset(0, -2))
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _postCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Escribe una respuesta...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      isDense: true,
                    ),
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _posting ? null : _postReply,
                  icon: _posting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2))
                      : const Icon(Icons.send),
                  color: AppColors.mediumGreen,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Post Bubble ───────────────────────────────────────────────────────────────
class _EPostBubble extends StatelessWidget {
  final String authorName;
  final bool isTeacher;
  final String body;
  final String createdAt;
  final bool isOriginal;

  const _EPostBubble({
    required this.authorName,
    required this.isTeacher,
    required this.body,
    required this.createdAt,
    required this.isOriginal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isOriginal
            ? AppColors.mediumGreen.withAlpha(15)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isOriginal
              ? AppColors.mediumGreen.withAlpha(50)
              : const Color(0xFFE5EDE5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: isTeacher
                    ? AppColors.mediumGreen.withAlpha(30)
                    : AppColors.gold.withAlpha(30),
                child: Text(
                  authorName.isNotEmpty
                      ? authorName[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isTeacher
                          ? AppColors.mediumGreen
                          : AppColors.gold),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(authorName,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12)),
                    ),
                    if (isTeacher) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                            color:
                                AppColors.mediumGreen.withAlpha(25),
                            borderRadius:
                                BorderRadius.circular(10)),
                        child: const Text('Docente',
                            style: TextStyle(
                                fontSize: 9,
                                color: AppColors.mediumGreen,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ],
                ),
              ),
              Text(
                createdAt.length > 10
                    ? createdAt.substring(0, 10)
                    : createdAt,
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(body,
              style: const TextStyle(fontSize: 13, height: 1.5)),
        ],
      ),
    );
  }
}
