import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

// ============================================================================
// USERS
// ============================================================================
class Users extends Table {
  TextColumn get id => text()(); // UUID as text
  TextColumn get email => text().unique()();
  TextColumn get passwordHash => text().nullable()();
  TextColumn get fullName => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastLoginAt => dateTime().nullable()();
  TextColumn get accountStatus => text().withDefault(
    const Constant('active'),
  )(); // 'active', 'suspended', 'deleted'
  TextColumn get externalIds => text().nullable()(); // JSON string

  @override
  Set<Column> get primaryKey => {id};
}

// ============================================================================
// CONVERSATION THREADS
// ============================================================================
class ConversationThreads extends Table {
  TextColumn get id => text()(); // UUID as text
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastActiveAt =>
      dateTime().withDefault(currentDateAndTime)();
  TextColumn get summary => text().nullable()();
  IntColumn get tokenUsageTotal => integer().withDefault(const Constant(0))();
  IntColumn get categoryId =>
      integer().nullable()(); // Will reference PreferenceCategories
  TextColumn get tags => text().nullable()(); // JSON array of strings

  @override
  Set<Column> get primaryKey => {id};
}

// ============================================================================
// MESSAGES
// ============================================================================
class Messages extends Table {
  TextColumn get id => text()(); // UUID as text
  TextColumn get threadId => text().references(
    ConversationThreads,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get parentMessageId =>
      text().nullable()(); // Self-reference for branching
  TextColumn get role =>
      text()(); // 'system', 'user', 'assistant', 'tool_call', 'tool_result'
  TextColumn get content => text()();
  TextColumn get modelName => text().nullable()();
  IntColumn get tokenCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get userRating => integer().nullable()(); // -1, 0, 1
  IntColumn get contextSegmentId => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

// ============================================================================
// CONVERSATION TAGS
// ============================================================================
class ConversationTags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get category => text().nullable()(); // e.g., 'Health', 'Education'
}

class ThreadTags extends Table {
  TextColumn get threadId => text().references(
    ConversationThreads,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get tagId => integer().references(
    ConversationTags,
    #id,
    onDelete: KeyAction.cascade,
  )();

  @override
  Set<Column> get primaryKey => {threadId, tagId};
}

// ============================================================================
// MEMORY FACTS
// ============================================================================
class MemoryFacts extends Table {
  TextColumn get id => text()(); // UUID as text
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get title => text().nullable()();
  TextColumn get content => text()();
  TextColumn get tags => text().nullable()(); // JSON array
  TextColumn get sourceMessageId => text().nullable()(); // References Messages
  DateTimeColumn get validUntil => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// ============================================================================
// TASKS
// ============================================================================
class Tasks extends Table {
  TextColumn get id => text()(); // UUID as text
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get priority =>
      text().withDefault(const Constant('medium'))(); // 'low', 'medium', 'high'
  DateTimeColumn get dueDate => dateTime().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// ============================================================================
// PREFERENCES
// ============================================================================
class PreferenceCategories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get description => text().nullable()();
}

class PreferenceDefinitions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer().references(PreferenceCategories, #id)();
  TextColumn get keyName => text().unique()();
  TextColumn get dataType =>
      text()(); // 'boolean', 'integer', 'string', 'enum', 'float'
  TextColumn get validOptions => text().nullable()(); // JSON array
  TextColumn get defaultValue => text()();
  TextColumn get description => text()();
  BoolColumn get isSystemCritical =>
      boolean().withDefault(const Constant(false))();
}

class UserPreferences extends Table {
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();
  IntColumn get defId => integer().references(PreferenceDefinitions, #id)();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {userId, defId};
}

// ============================================================================
// DOCUMENTS
// ============================================================================
class Documents extends Table {
  TextColumn get id => text()(); // UUID as text
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get filename => text()();
  TextColumn get filePath => text()();
  TextColumn get fileType => text()();
  IntColumn get fileSizeBytes => integer()();
  TextColumn get contentExtracted => text().nullable()();
  TextColumn get metadata => text().nullable()(); // JSON
  DateTimeColumn get uploadedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// ============================================================================
// TOOLS
// ============================================================================
class ToolDefinitions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get description => text()();
  TextColumn get inputSchema => text()(); // JSON schema
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class ToolExecutions extends Table {
  TextColumn get id => text()(); // UUID as text
  TextColumn get messageId => text().references(Messages, #id)();
  IntColumn get toolId => integer().references(ToolDefinitions, #id)();
  TextColumn get inputArgs => text()(); // JSON
  TextColumn get output => text().nullable()();
  BoolColumn get isSuccess => boolean()();
  TextColumn get errorMessage => text().nullable()();
  DateTimeColumn get executedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// ============================================================================
// OBSERVABILITY
// ============================================================================
class TokenUsageLedger extends Table {
  TextColumn get id => text()(); // UUID as text
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get threadId =>
      text().nullable()(); // References ConversationThreads
  TextColumn get messageId => text().nullable()(); // References Messages
  TextColumn get modelName => text()();
  IntColumn get promptTokens => integer()();
  IntColumn get completionTokens => integer()();
  IntColumn get totalTokens => integer()();
  DateTimeColumn get recordedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// ============================================================================
// RLHF (Reinforcement Learning from Human Feedback)
// ============================================================================
class RlhfComparisons extends Table {
  TextColumn get id => text()(); // UUID as text
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get promptMessageId => text().references(Messages, #id)();
  TextColumn get chosenMessageId => text().references(Messages, #id)();
  TextColumn get rejectedMessageId => text().references(Messages, #id)();
  TextColumn get reason => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// ============================================================================
// SYSTEM PROMPTS
// ============================================================================
class SystemPrompts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get promptTemplate => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

// ============================================================================
// DATABASE DEFINITION
// ============================================================================
@DriftDatabase(
  tables: [
    Users,
    ConversationThreads,
    Messages,
    ConversationTags,
    ThreadTags,
    MemoryFacts,
    Tasks,
    PreferenceCategories,
    PreferenceDefinitions,
    UserPreferences,
    Documents,
    ToolDefinitions,
    ToolExecutions,
    TokenUsageLedger,
    RlhfComparisons,
    SystemPrompts,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Migration from v1 to v2 (added Memories)
        if (from < 2) {
          try {
            await m.createTable(memoryFacts);
          } catch (e) {
            // Ignore if already exists
          }
        }

        // Migration from v2 to v3 (complete schema overhaul)
        if (from < 3) {
          try {
            // Create all new tables
            await m.createTable(users);
            await m.createTable(conversationTags);
            await m.createTable(threadTags);
            await m.createTable(tasks);
            await m.createTable(preferenceCategories);
            await m.createTable(preferenceDefinitions);
            await m.createTable(userPreferences);
            await m.createTable(documents);
            await m.createTable(toolDefinitions);
            await m.createTable(toolExecutions);
            await m.createTable(tokenUsageLedger);
            await m.createTable(rlhfComparisons);
            await m.createTable(systemPrompts);
          } catch (e) {
            // Ignore
          }
        }

        // Migration to v4: Fix missing memory_facts table
        if (from < 4) {
          try {
            await m.createTable(memoryFacts);
          } catch (e) {
            // Likely already exists
          }
        }

        // Migration to v5: Add lastActiveAt to conversationThreads
        if (from < 5) {
          try {
            await m.addColumn(
              conversationThreads,
              conversationThreads.lastActiveAt,
            );
          } catch (e) {
            // Ignore if column already exists
          }
        }
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'lena.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
