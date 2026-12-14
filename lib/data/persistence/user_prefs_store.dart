import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/capture/capture_frames.dart';
import '../../domain/store/library_grouping.dart';
import '../store/record_store.dart';
import '../../domain/store/record_store_state.dart';
import 'record_codec.dart';

class UserPrefsSnapshot {
  const UserPrefsSnapshot({
    this.maskByDefault = true,
    this.libraryGrouping = LibraryGrouping.time,
    this.localProcessing = true,
    this.appLock = false,
    this.languageCode,
    this.countryCode,
    this.appearanceCode,
    this.frameId = 'a4',
    this.groupOrder = captureGroups,
    this.selectedByGroup,
    this.customRatios = const [],
  });

  final bool maskByDefault;
  final LibraryGrouping libraryGrouping;
  final bool localProcessing;
  final bool appLock;
  final String? languageCode;
  final String? countryCode;
  final String? appearanceCode;
  final String frameId;
  final List<FrameGroup> groupOrder;
  final Map<FrameGroup, String>? selectedByGroup;
  final List<CustomRatio> customRatios;
}

class UserPrefsStore {
  UserPrefsStore(this._prefs);

  static const _mask = 'cfg_mask_by_default';
  static const _libraryGrouping = 'cfg_library_grouping';
  static const _local = 'cfg_local_processing';
  static const _lock = 'cfg_app_lock';
  static const _language = 'cfg_language';
  static const _country = 'cfg_country';
  static const _appearance = 'cfg_appearance';
  static const _frameId = 'cfg_frame_id';
  static const _groupOrder = 'cfg_group_order';
  static const _selectedByGroup = 'cfg_selected_by_group';
  static const _customRatios = 'cfg_custom_ratios';

  final SharedPreferences _prefs;

  static Future<UserPrefsStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    return UserPrefsStore(prefs);
  }

  LibraryGrouping _readGrouping() {
    final raw = _prefs.getString(_libraryGrouping);
    for (final value in LibraryGrouping.values) {
      if (value.name == raw) return value;
    }
    return LibraryGrouping.time;
  }

  UserPrefsSnapshot load() {
    return UserPrefsSnapshot(
      maskByDefault: _prefs.getBool(_mask) ?? true,
      libraryGrouping: _readGrouping(),
      localProcessing: _prefs.getBool(_local) ?? true,
      appLock: _prefs.getBool(_lock) ?? false,
      languageCode: _prefs.getString(_language),
      countryCode: _prefs.getString(_country),
      appearanceCode: _prefs.getString(_appearance),
      frameId: _prefs.getString(_frameId) ?? defaultFrameId[FrameGroup.file]!,
      groupOrder: RecordCodec.decodePrefsGroupOrder(_prefs.getString(_groupOrder)),
      selectedByGroup: RecordCodec.decodeSelectedByGroup(
        _prefs.getString(_selectedByGroup),
      ),
      customRatios: RecordCodec.decodeCustomRatios(_prefs.getString(_customRatios)),
    );
  }

  Future<void> saveFromState(RecordStoreState state) async {
    await _prefs.setBool(_mask, state.maskByDefault);
    await _prefs.setString(_libraryGrouping, state.libraryGrouping.name);
    await _prefs.setBool(_local, state.localProcessing);
    await _prefs.setBool(_lock, state.appLock);
    if (state.languageCode == null) {
      await _prefs.remove(_language);
    } else {
      await _prefs.setString(_language, state.languageCode!);
    }
    if (state.countryCode == null) {
      await _prefs.remove(_country);
    } else {
      await _prefs.setString(_country, state.countryCode!);
    }
    if (state.appearanceCode == null) {
      await _prefs.remove(_appearance);
    } else {
      await _prefs.setString(_appearance, state.appearanceCode!);
    }
    await _prefs.setString(_frameId, state.frameId);
    await _prefs.setString(
      _groupOrder,
      RecordCodec.encodePrefsGroupOrder(state.groupOrder),
    );
    await _prefs.setString(
      _selectedByGroup,
      RecordCodec.encodeSelectedByGroup(state.selectedByGroup),
    );
    await _prefs.setString(
      _customRatios,
      RecordCodec.encodeCustomRatios(state.customRatios),
    );
  }

  Future<void> saveFromStore(RecordStore store) async {
    await _prefs.setBool(_mask, store.maskByDefault);
    await _prefs.setString(_libraryGrouping, store.libraryGrouping.name);
    await _prefs.setBool(_local, store.localProcessing);
    await _prefs.setBool(_lock, store.appLock);
    if (store.languageCode == null) {
      await _prefs.remove(_language);
    } else {
      await _prefs.setString(_language, store.languageCode!);
    }
    if (store.countryCode == null) {
      await _prefs.remove(_country);
    } else {
      await _prefs.setString(_country, store.countryCode!);
    }
    if (store.appearanceCode == null) {
      await _prefs.remove(_appearance);
    } else {
      await _prefs.setString(_appearance, store.appearanceCode!);
    }
    await _prefs.setString(_frameId, store.frameId);
    await _prefs.setString(
      _groupOrder,
      RecordCodec.encodePrefsGroupOrder(store.groupOrder),
    );
    await _prefs.setString(
      _selectedByGroup,
      RecordCodec.encodeSelectedByGroup(store.selectedByGroup),
    );
    await _prefs.setString(
      _customRatios,
      RecordCodec.encodeCustomRatios(store.customRatios),
    );
  }
}