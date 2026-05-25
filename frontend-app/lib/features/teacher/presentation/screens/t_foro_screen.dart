// =============================================================================
// Archivo      : lib/features/teacher/presentation/screens/t_foro_screen.dart
// Descripción  : Pantalla de foro del docente. Permite seleccionar un curso,
//                ver los hilos de foro (actividades tipo FORUM), crear nuevos
//                hilos y participar en discusiones con los estudiantes.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, auth_provider, teacher_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../data/teacher_repository.dart';

// ── Courses state/cubit ───────────────────────────────────────────────────────
sealed class _TForoCoursesState {}
class _TForoCoursesLoading extends _TForoCoursesState {}
class _TForoCoursesLoaded extends _TForoCoursesState {
  final List<Course> courses;
  _TForoCoursesLoaded(this.courses);
}
class _TForoCoursesError extends _TForoCoursesState {
  final String msg;
  _TForoCoursesError(this.msg);
}

class _TForoCoursesCubit extends Cubit<_TForoCoursesState> {
  final String instId;
  final String userId;
  _TForoCoursesCubit(this.instId, this.userId)
      : super(_TForoCoursesLoading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final courses =
          await teacherRepository.getMyCourses(instId, userId);
      emit(_TForoCoursesLoaded(courses));
    } catch (e) {
      emit(_TForoCoursesError(e.toString()));
    }
  }
}

// ── Threads state/cubit ───────────────────────────────────────────────────────
sealed class _TForoThreadsState {}
class _TForoThreadsLoading extends _TForoThreadsState {}
class _TForoThreadsLoaded extends _TForoThreadsState {
  final List<ForumThread> threads;
  _TForoThreadsLoaded(this.threads);
}
class _TForoThreadsError extends _TForoThreadsState {
  final String msg;
  _TForoThreadsError(this.msg);
}

class _TForoThreadsCubit extends Cubit<_TForoThreadsState> {
  final String courseId;
  _TForoThreadsCubit(this.courseId) : super(_TForoThreadsLoading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final threads = await teacherRepository.getForumThreads(courseId);
      emit(_TForoThreadsLoaded(threads));
    } catch (e) {
      emit(_TForoThreadsError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_TForoThreadsLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class TForoScreen extends StatefulWidget {
  const TForoScreen({super.key});

  @override
  State<TForoScreen> createState() => _TForoScreenState();
}

class _TForoScreenState extends State<TForoScreen> {
  late final _TForoCoursesCubit _coursesCubit;
  _TForoThreadsCubit? _threadsCubit;
  String? _courseId;

  @override
  void initState() {
    super.initState();
    final authState =
        context.read<AuthCubit>().state as AuthAuthenticated?;
    _coursesCubit = _TForoCoursesCubit(
      authState?.institutionId ?? '',
      authState?.user.id ?? '',
    );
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
      _threadsCubit = _TForoThreadsCubit(courseId);
    });
  }

  void _showCreateThread() {
    if (_courseId == null || _threadsCubit == null) return;
    final threadsCubit = _threadsCubit!;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CreateThreadSheet(
        courseId: _courseId!,
        onCreated: () => threadsCubit.reload(),
      ),
    );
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
                const Text('Discusión por curso',
                    style: TextStyle(
                        color: AppColors.textMuted, fontSize: 13)),
                const SizedBox(height: 16),
              ],
            ),
          ),
          BlocBuilder<_TForoCoursesCubit, _TForoCoursesState>(
            bloc: _coursesCubit,
            builder: (context, state) {
              if (state is _TForoCoursesLoading) {
                return const SizedBox(
                    height: 40,
                    child: Center(
                        child: CircularProgressIndicator(
                            strokeWidth: 2)));
              }
              if (state is _TForoCoursesError) {
                return Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(state.msg,
                        style: TextStyle(
                            color: Colors.red.shade600,
                            fontSize: 12)));
              }
              final courses = (state as _TForoCoursesLoaded).courses;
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
                    child: _TThreadList(
                      onTapThread: (thread) =>
                          Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                            builder: (_) =>
                                _ThreadDetailPage(thread: thread)),
                      ),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: _courseId == null
          ? null
          : FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text('Nuevo hilo'),
              backgroundColor: AppColors.mediumGreen,
              foregroundColor: Colors.white,
              onPressed: _showCreateThread,
            ),
    );
  }
}

// ── Thread List ───────────────────────────────────────────────────────────────
class _TThreadList extends StatelessWidget {
  final void Function(ForumThread thread) onTapThread;
  const _TThreadList({required this.onTapThread});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<_TForoThreadsCubit, _TForoThreadsState>(
      builder: (context, state) {
        if (state is _TForoThreadsLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is _TForoThreadsError) {
          return Center(child: Text(state.msg));
        }
        final threads = (state as _TForoThreadsLoaded).threads;
        return RefreshIndicator(
          onRefresh: () =>
              context.read<_TForoThreadsCubit>().reload(),
          child: threads.isEmpty
              ? _empty()
              : ListView.builder(
                  padding:
                      const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: threads.length,
                  itemBuilder: (_, i) => _ThreadCard(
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
class _ThreadCard extends StatelessWidget {
  final ForumThread thread;
  final VoidCallback onTap;
  const _ThreadCard({required this.thread, required this.onTap});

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

// ── Create Thread Sheet ───────────────────────────────────────────────────────
class _CreateThreadSheet extends StatefulWidget {
  final String courseId;
  final VoidCallback onCreated;
  const _CreateThreadSheet(
      {required this.courseId, required this.onCreated});

  @override
  State<_CreateThreadSheet> createState() => _CreateThreadSheetState();
}

class _CreateThreadSheetState extends State<_CreateThreadSheet> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Nuevo hilo',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.darkGreen)),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Título *',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _body,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!,
                  style: const TextStyle(
                      color: Colors.red, fontSize: 12)),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: AppColors.mediumGreen),
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Publicar hilo'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_title.text.trim().isEmpty) {
      setState(() => _error = 'El título es obligatorio');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await teacherRepository.createForumThread({
        'course': widget.courseId,
        'title': _title.text.trim(),
        'body': _body.text.trim(),
      });
      if (mounted) Navigator.pop(context);
      widget.onCreated();
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }
}

// ── Thread Detail Page ────────────────────────────────────────────────────────
class _ThreadDetailPage extends StatefulWidget {
  final ForumThread thread;
  const _ThreadDetailPage({required this.thread});

  @override
  State<_ThreadDetailPage> createState() => _ThreadDetailPageState();
}

class _ThreadDetailPageState extends State<_ThreadDetailPage> {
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
          await teacherRepository.getForumPosts(widget.thread.id);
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
      final post = await teacherRepository.createForumPost(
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
                  _PostBubble(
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
                    ..._posts.map((p) => _PostBubble(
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
class _PostBubble extends StatelessWidget {
  final String authorName;
  final bool isTeacher;
  final String body;
  final String createdAt;
  final bool isOriginal;

  const _PostBubble({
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
