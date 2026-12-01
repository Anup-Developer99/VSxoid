import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../theme/app_theme.dart';

class IdeWorkspace extends StatefulWidget {
  const IdeWorkspace({super.key});

  @override
  State<IdeWorkspace> createState() => _IdeWorkspaceState();
}

class _IdeWorkspaceState extends State<IdeWorkspace> {
  Directory? _project;
  final List<_EditorTab> _tabs = [];
  int _activeTab = -1;
  bool _showExplorer = true;
  final ScrollController _editorScroll = ScrollController();
  final ScrollController _gutterScroll = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  _EditorTab? get _currentTab =>
      _activeTab >= 0 && _activeTab < _tabs.length ? _tabs[_activeTab] : null;

  @override
  void initState() {
    super.initState();
    _editorScroll.addListener(_syncGutter);
  }

  @override
  void dispose() {
    _editorScroll.removeListener(_syncGutter);
    _editorScroll.dispose();
    _gutterScroll.dispose();
    for (final tab in _tabs) {
      tab.dispose();
    }
    super.dispose();
  }

  void _syncGutter() {
    if (!_gutterScroll.hasClients) return;
    final offset = _editorScroll.hasClients ? _editorScroll.offset : 0.0;
    final target = offset.clamp(0.0, _gutterScroll.position.maxScrollExtent).toDouble();
    if ((_gutterScroll.offset - target).abs() > 0.5) {
      _gutterScroll.jumpTo(target);
    }
  }

  Future<void> _openProject() async {
    try {
      final path = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Open project folder',
      );
      if (path == null) return;
      setState(() {
        _project = Directory(path);
        _showExplorer = true;
      });
      if (mounted) _showMessage('Project opened');
    } catch (error) {
      _showMessage('Could not open folder: $error');
    }
  }

  Future<void> _createProject() async {
    final name = await _askName('New project', 'Project name');
    if (name == null) return;
    final safeName = _safeName(name);
    if (safeName.isEmpty) {
      _showMessage('Enter a valid project name');
      return;
    }
    try {
      final docs = await getApplicationDocumentsDirectory();
      final base = Directory('${docs.path}/VSxoidProjects');
      await base.create(recursive: true);
      final folder = Directory('${base.path}/$safeName');
      if (await folder.exists()) {
        _showMessage('A project with that name already exists');
        return;
      }
      await folder.create(recursive: true);
      await File('${folder.path}/README.md').writeAsString('# $safeName\n\nCreated with VSxoid.\n');
      setState(() => _project = folder);
      await _openFile(File('${folder.path}/README.md'));
      _showMessage('Project created in app storage');
    } catch (error) {
      _showMessage('Project creation failed: $error');
    }
  }

  String _safeName(String value) =>
      value.trim().replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');

  Future<String?> _askName(String title, String hint) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('CREATE'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<void> _createFile({bool folder = false}) async {
    final root = _project;
    if (root == null) {
      _showMessage('Open or create a project first');
      return;
    }
    final name = await _askName(folder ? 'New folder' : 'New file', folder ? 'Folder name' : 'File name');
    if (name == null) return;
    final clean = _safeName(name);
    if (clean.isEmpty || clean.contains('..')) {
      _showMessage('Enter a valid name');
      return;
    }
    try {
      final path = '${root.path}/$clean';
      if (folder) {
        await Directory(path).create(recursive: true);
      } else {
        final file = File(path);
        await file.parent.create(recursive: true);
        if (await file.exists()) {
          _showMessage('That file already exists');
          return;
        }
        await file.create();
        await _openFile(file);
      }
      setState(() {});
      _showMessage(folder ? 'Folder created' : 'File created');
    } catch (error) {
      _showMessage('Could not create item: $error');
    }
  }

  Future<void> _openFile(File file) async {
    final existing = _tabs.indexWhere((tab) => tab.file.path == file.path);
    if (existing >= 0) {
      setState(() => _activeTab = existing);
      return;
    }
    try {
      final content = await file.readAsString();
      final tab = _EditorTab(file: file, text: content);
      tab.controller.addListener(() {
        if (!mounted) return;
        setState(() => tab.dirty = tab.controller.text != tab.savedText);
      });
      setState(() {
        _tabs.add(tab);
        _activeTab = _tabs.length - 1;
      });
      _scaffoldKey.currentState?.closeDrawer();
    } catch (error) {
      _showMessage('This file could not be opened as text: $error');
    }
  }


  Future<void> _saveCurrent() async {
    final tab = _currentTab;
    if (tab != null) await _saveTab(tab);
  }

  Future<bool> _saveTab(_EditorTab tab) async {
    try {
      await tab.file.writeAsString(tab.controller.text);
      if (!mounted) return false;
      setState(() {
        tab.savedText = tab.controller.text;
        tab.dirty = false;
      });
      _showMessage('Saved ${tab.file.uri.pathSegments.last}');
      return true;
    } catch (error) {
      _showMessage('Save failed: $error');
      return false;
    }
  }

  void _closeTab(int index) {
    final tab = _tabs[index];
    if (tab.dirty) {
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Unsaved changes'),
          content: Text('Save changes to ${tab.file.uri.pathSegments.last} before closing?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _removeTab(index);
              },
              child: const Text('DISCARD'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final saved = await _saveTab(tab);
                if (saved) _removeTab(index);
              },
              child: const Text('SAVE'),
            ),
          ],
        ),
      );
      return;
    }
    _removeTab(index);
  }

  void _removeTab(int index) {
    setState(() {
      _tabs.removeAt(index).dispose();
      if (_tabs.isEmpty) {
        _activeTab = -1;
      } else if (_activeTab > index) {
        _activeTab--;
      } else if (_activeTab == index) {
        _activeTab = (index - 1).clamp(0, _tabs.length - 1);
      }
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        final explorer = _buildExplorer();
        return Scaffold(
          key: _scaffoldKey,
          drawer: wide ? null : Drawer(child: SafeArea(child: explorer)),
          appBar: AppBar(
            leading: wide
                ? const Padding(
                    padding: EdgeInsets.only(left: 13),
                    child: Icon(Icons.code_rounded, color: AppTheme.accent, size: 23),
                  )
                : Builder(
                    builder: (context) => IconButton(
                      tooltip: 'Open explorer',
                      onPressed: () => Scaffold.of(context).openDrawer(),
                      icon: const Icon(Icons.menu_rounded),
                    ),
                  ),
            titleSpacing: wide ? 12 : 0,
            title: Row(
              children: [
                const Text('VSxoid'),
                const SizedBox(width: 9),
                Flexible(
                  child: Text(
                    _project?.uri.pathSegments.where((e) => e.isNotEmpty).last ?? 'No Folder',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppTheme.muted, fontSize: 12, fontWeight: FontWeight.w400),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Open folder',
                onPressed: _openProject,
                icon: const Icon(Icons.folder_open_outlined, size: 20),
              ),
              IconButton(
                tooltip: 'New file',
                onPressed: () => _createFile(),
                icon: const Icon(Icons.note_add_outlined, size: 20),
              ),
              IconButton(
                tooltip: 'Save',
                onPressed: _saveCurrent,
                icon: const Icon(Icons.save_outlined, color: AppTheme.accent, size: 20),
              ),
              const SizedBox(width: 5),
            ],
          ),
          body: Row(
            children: [
              if (wide && _showExplorer) SizedBox(width: 238, child: explorer),
              Expanded(
                child: Column(
                  children: [
                    _buildEditorToolbar(wide: wide),
                    _buildTabs(),
                    Expanded(child: _buildEditor()),
                    _buildStatusBar(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExplorer() {
    final root = _project;
    return Container(
      color: AppTheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 43,
            padding: const EdgeInsets.only(left: 15, right: 5),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.border))),
            child: Row(
              children: [
                const Expanded(
                  child: Text('EXPLORER', style: TextStyle(fontSize: 11, letterSpacing: 1.1, fontWeight: FontWeight.w700, color: AppTheme.muted)),
                ),
                _SmallIconButton(icon: Icons.note_add_outlined, tooltip: 'New file', onTap: () => _createFile()),
                _SmallIconButton(icon: Icons.create_new_folder_outlined, tooltip: 'New folder', onTap: () => _createFile(folder: true)),
                _SmallIconButton(icon: Icons.refresh_rounded, tooltip: 'Refresh', onTap: () => setState(() {})),
              ],
            ),
          ),
          if (root == null)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.folder_open_outlined, size: 38, color: AppTheme.muted),
                      const SizedBox(height: 12),
                      const Text('No folder opened', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      const Text('Open an existing folder or create a project to start editing.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted, fontSize: 12, height: 1.5)),
                      const SizedBox(height: 14),
                      _ExplorerAction(label: 'Open Folder', icon: Icons.folder_open, onTap: _openProject),
                      const SizedBox(height: 8),
                      _ExplorerAction(label: 'New Project', icon: Icons.add, onTap: _createProject),
                    ],
                  ),
                ),
              ),
            )
          else ...[
            InkWell(
              onTap: () {},
              child: Padding(
                padding: const EdgeInsets.fromLTRB(13, 13, 8, 9),
                child: Row(
                  children: [
                    const Icon(Icons.keyboard_arrow_down, size: 17, color: AppTheme.muted),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(root.uri.pathSegments.where((e) => e.isNotEmpty).last.toUpperCase(), overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: .5)),
                    ),
                    _SmallIconButton(icon: Icons.more_horiz, tooltip: 'Project actions', onTap: _openProject),
                  ],
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<FileSystemEntity>>(
                future: _listDirectory(root),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)));
                  }
                  final items = snapshot.data ?? [];
                  if (items.isEmpty) {
                    return const Center(child: Text('This folder is empty', style: TextStyle(color: AppTheme.muted, fontSize: 12)));
                  }
                  return ListView(
                    padding: const EdgeInsets.only(bottom: 18),
                    children: items.map((item) => _TreeNode(entity: item, depth: 0, onOpen: _openFile)).toList(),
                  );
                },
              ),
            ),
          ],
          const Divider(height: 1),
          SizedBox(
            height: 43,
            child: Row(
              children: [
                const SizedBox(width: 13),
                const Icon(Icons.account_circle_outlined, size: 18, color: AppTheme.muted),
                const SizedBox(width: 9),
                const Expanded(child: Text('Local Workspace', style: TextStyle(fontSize: 11, color: AppTheme.muted))),
                _SmallIconButton(icon: Icons.settings_outlined, tooltip: 'Settings', onTap: () => _showMessage('Settings are planned after Phase 3')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<List<FileSystemEntity>> _listDirectory(Directory directory) async {
    final items = await directory.list(followLinks: false).toList();
    items.sort((a, b) {
      final ad = a is Directory ? 0 : 1;
      final bd = b is Directory ? 0 : 1;
      if (ad != bd) return ad.compareTo(bd);
      return a.uri.pathSegments.last.toLowerCase().compareTo(b.uri.pathSegments.last.toLowerCase());
    });
    return items;
  }

  Widget _buildEditorToolbar({required bool wide}) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(
        color: AppTheme.background,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          _ToolbarButton(icon: Icons.folder_open_outlined, label: 'Files', onTap: () {
            if (wide) {
              setState(() => _showExplorer = !_showExplorer);
            } else {
              _scaffoldKey.currentState?.openDrawer();
            }
          }),
          const SizedBox(width: 12),
          const Text('›', style: TextStyle(color: AppTheme.muted, fontSize: 17)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _currentTab?.file.uri.pathSegments.last ?? 'Editor',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppTheme.muted, fontSize: 11),
            ),
          ),
          _SmallIconButton(icon: Icons.keyboard_arrow_up, tooltip: 'Previous tab', onTap: () {
            if (_tabs.isNotEmpty) setState(() => _activeTab = (_activeTab - 1).clamp(0, _tabs.length - 1));
          }),
          _SmallIconButton(icon: Icons.keyboard_arrow_down, tooltip: 'Next tab', onTap: () {
            if (_tabs.isNotEmpty) setState(() => _activeTab = (_activeTab + 1) % _tabs.length);
          }),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      height: 40,
      decoration: const BoxDecoration(color: AppTheme.surface, border: Border(bottom: BorderSide(color: AppTheme.border))),
      child: _tabs.isEmpty
          ? const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Text('NO OPEN EDITORS', style: TextStyle(fontSize: 10, letterSpacing: 1, color: AppTheme.muted)),
              ),
            )
          : ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _tabs.length,
              itemBuilder: (context, index) {
                final tab = _tabs[index];
                final selected = index == _activeTab;
                return InkWell(
                  onTap: () {
                    setState(() => _activeTab = index);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    constraints: const BoxConstraints(minWidth: 112, maxWidth: 190),
                    padding: const EdgeInsets.only(left: 12, right: 7),
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.background : AppTheme.surface,
                      border: Border(
                        top: BorderSide(color: selected ? AppTheme.accent : Colors.transparent, width: 2),
                        right: const BorderSide(color: AppTheme.border, width: .7),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(_fileIcon(tab.file.path), size: 14, color: _fileColor(tab.file.path)),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(tab.file.uri.pathSegments.last + (tab.dirty ? ' •' : ''), overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: selected ? AppTheme.text : AppTheme.muted)),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _closeTab(index),
                          child: const Padding(padding: EdgeInsets.all(3), child: Icon(Icons.close, size: 13, color: AppTheme.muted)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildEditor() {
    final tab = _currentTab;
    if (tab == null) {
      return Container(
        color: AppTheme.background,
        alignment: Alignment.center,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.code_rounded, size: 54, color: AppTheme.selection),
                const SizedBox(height: 15),
                const Text('VSxoid Editor', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
                const SizedBox(height: 7),
                const Text('Open a file from Explorer, or create a new file to begin coding.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted, fontSize: 12, height: 1.6)),
                const SizedBox(height: 18),
                _ExplorerAction(label: 'Open Folder', icon: Icons.folder_open, onTap: _openProject),
                const SizedBox(height: 8),
                _ExplorerAction(label: 'New Project', icon: Icons.add, onTap: _createProject),
              ],
            ),
          ),
        ),
      );
    }
    return Container(
      color: AppTheme.background,
      child: Column(
        children: [
          Container(
            height: 27,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.centerLeft,
            color: AppTheme.background,
            child: Text(
              tab.file.uri.pathSegments.skip(tab.file.uri.pathSegments.length > 2 ? tab.file.uri.pathSegments.length - 2 : 0).join(' / '),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: AppTheme.muted),
            ),
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 43,
                  color: AppTheme.background,
                  padding: const EdgeInsets.only(top: 7, right: 8),
                  child: ListView.builder(
                    controller: _gutterScroll,
                    itemExtent: 20.15,
                    padding: EdgeInsets.zero,
                    itemCount: tab.controller.text.split('\n').length,
                    itemBuilder: (context, index) => Text(
                      '${index + 1}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        height: 1.55,
                        color: Color(0xFF687181),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 7, right: 12),
                    child: TextField(
                      key: ValueKey(tab.file.path),
                      controller: tab.controller,
                      scrollController: _editorScroll,
                      expands: true,
                      minLines: null,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      textAlignVertical: TextAlignVertical.top,
                      autocorrect: false,
                      enableSuggestions: false,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12.5,
                        height: 1.55,
                        color: Color(0xFFD7DEE9),
                      ),
                      cursorColor: AppTheme.accent,
                      decoration: const InputDecoration(
                        filled: false,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        isCollapsed: true,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBar() {
    final tab = _currentTab;
    return Container(
      height: 25,
      color: const Color(0xFF263B3A),
      padding: const EdgeInsets.symmetric(horizontal: 9),
      child: Row(
        children: [
          const Icon(Icons.code, size: 12, color: Colors.white),
          const SizedBox(width: 6),
          const Text('VSxoid', style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              tab == null ? 'Ready' : '${tab.file.path.split('.').last.toUpperCase()}  •  UTF-8',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: Colors.white70),
            ),
          ),
          if (tab != null) ...[
            const Text('Ln ', style: TextStyle(fontSize: 10, color: Colors.white70)),
            Text('${tab.controller.selection.baseOffset < 0 ? 1 : tab.controller.text.substring(0, tab.controller.selection.baseOffset.clamp(0, tab.controller.text.length)).split('\n').length}', style: const TextStyle(fontSize: 10, color: Colors.white)),
            const SizedBox(width: 9),
            const Text('Spaces: 2', style: TextStyle(fontSize: 10, color: Colors.white70)),
          ],
        ],
      ),
    );
  }
}

class _EditorTab {
  _EditorTab({required this.file, required String text})
      : controller = _SyntaxController(text: text, extension: file.path.split('.').last.toLowerCase()),
        savedText = text;

  final File file;
  final _SyntaxController controller;
  String savedText;
  bool dirty = false;

  void dispose() => controller.dispose();
}

class _SyntaxController extends TextEditingController {
  _SyntaxController({required super.text, required this.extension});

  final String extension;

  static const _keywords = <String>{
    'abstract', 'as', 'async', 'await', 'break', 'case', 'catch', 'class',
    'const', 'continue', 'default', 'do', 'else', 'enum', 'extends', 'final',
    'for', 'from', 'function', 'if', 'implements', 'import', 'in', 'interface',
    'let', 'new', 'null', 'private', 'public', 'return', 'static', 'super',
    'switch', 'this', 'throw', 'try', 'var', 'void', 'while', 'with', 'yield',
    'def', 'elif', 'except', 'False', 'True', 'None', 'print', 'self',
    'int', 'double', 'String', 'bool', 'List', 'Map',
  };

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final source = text;
    final pattern = RegExp(
      r"""("(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|//[^\n]*|#[^\n]*|\b[A-Za-z_][A-Za-z0-9_]*\b|\b\d+(?:\.\d+)?\b)""",
    );
    final spans = <TextSpan>[];
    var cursor = 0;
    for (final match in pattern.allMatches(source)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: source.substring(cursor, match.start)));
      }
      final token = match.group(0)!;
      Color? color;
      if (token.startsWith('"') || token.startsWith("'")) {
        color = const Color(0xFFCE9178);
      } else if (token.startsWith('//') || token.startsWith('#')) {
        color = const Color(0xFF7F9B83);
      } else if (RegExp(r'^\d').hasMatch(token)) {
        color = const Color(0xFFB5CEA8);
      } else if (_keywords.contains(token)) {
        color = const Color(0xFFC586C0);
      }
      spans.add(TextSpan(
        text: token,
        style: color == null ? null : TextStyle(color: color),
      ));
      cursor = match.end;
    }
    if (cursor < source.length) {
      spans.add(TextSpan(text: source.substring(cursor)));
    }
    return TextSpan(style: style, children: spans);
  }
}

class _TreeNode extends StatefulWidget {
  const _TreeNode({required this.entity, required this.depth, required this.onOpen});

  final FileSystemEntity entity;
  final int depth;
  final ValueChanged<File> onOpen;

  @override
  State<_TreeNode> createState() => _TreeNodeState();
}

class _TreeNodeState extends State<_TreeNode> {
  bool _expanded = false;
  Future<List<FileSystemEntity>>? _children;

  @override
  Widget build(BuildContext context) {
    final directory = widget.entity is Directory;
    final name = widget.entity.uri.pathSegments.where((e) => e.isNotEmpty).last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () {
            if (directory) {
              setState(() {
                _expanded = !_expanded;
                _children ??= _listChildren(widget.entity as Directory);
              });
            } else {
              widget.onOpen(File(widget.entity.path));
            }
          },
          child: Container(
            height: 31,
            padding: EdgeInsets.only(left: 10 + widget.depth * 14, right: 8),
            child: Row(
              children: [
                if (directory)
                  Icon(_expanded ? Icons.keyboard_arrow_down : Icons.chevron_right, size: 16, color: AppTheme.muted)
                else
                  const SizedBox(width: 16),
                const SizedBox(width: 4),
                Icon(directory ? (_expanded ? Icons.folder_open : Icons.folder) : _fileIcon(widget.entity.path), size: 15, color: directory ? const Color(0xFFD8B36A) : _fileColor(widget.entity.path)),
                const SizedBox(width: 7),
                Expanded(child: Text(name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: AppTheme.text))),
              ],
            ),
          ),
        ),
        if (directory && _expanded)
          FutureBuilder<List<FileSystemEntity>>(
            future: _children,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(padding: EdgeInsets.all(8), child: LinearProgressIndicator(minHeight: 2));
              }
              return Column(
                children: (snapshot.data ?? []).map((child) => _TreeNode(entity: child, depth: widget.depth + 1, onOpen: widget.onOpen)).toList(),
              );
            },
          ),
      ],
    );
  }

  Future<List<FileSystemEntity>> _listChildren(Directory directory) async {
    final items = await directory.list(followLinks: false).toList();
    items.sort((a, b) {
      final ad = a is Directory ? 0 : 1;
      final bd = b is Directory ? 0 : 1;
      if (ad != bd) return ad.compareTo(bd);
      return a.uri.pathSegments.last.toLowerCase().compareTo(b.uri.pathSegments.last.toLowerCase());
    });
    return items;
  }
}

class _SmallIconButton extends StatelessWidget {
  const _SmallIconButton({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 29, height: 30),
        icon: Icon(icon, size: 16, color: AppTheme.muted),
      );
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(5),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
          child: Row(
            children: [
              Icon(icon, size: 15, color: AppTheme.muted),
              const SizedBox(width: 5),
              Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.muted)),
            ],
          ),
        ),
      );
}

class _ExplorerAction extends StatelessWidget {
  const _ExplorerAction({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 39,
        child: OutlinedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 16),
          label: Text(label, style: const TextStyle(fontSize: 12)),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.text,
            side: const BorderSide(color: AppTheme.border),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
          ),
        ),
      );
}

IconData _fileIcon(String path) {
  final ext = path.split('.').last.toLowerCase();
  switch (ext) {
    case 'dart':
      return Icons.flutter_dash;
    case 'py':
      return Icons.data_object;
    case 'js':
    case 'ts':
      return Icons.javascript;
    case 'html':
      return Icons.html;
    case 'css':
      return Icons.css;
    case 'json':
      return Icons.data_object;
    case 'md':
      return Icons.article_outlined;
    case 'png':
    case 'jpg':
    case 'jpeg':
    case 'webp':
      return Icons.image_outlined;
    default:
      return Icons.insert_drive_file_outlined;
  }
}

Color _fileColor(String path) {
  final ext = path.split('.').last.toLowerCase();
  switch (ext) {
    case 'dart':
      return const Color(0xFF55B8F5);
    case 'py':
      return const Color(0xFFFFD166);
    case 'js':
    case 'ts':
      return const Color(0xFFE8D44D);
    case 'html':
      return const Color(0xFFE98255);
    case 'css':
      return const Color(0xFF7BAAF7);
    case 'json':
      return const Color(0xFFB6C97B);
    default:
      return AppTheme.muted;
  }
}
