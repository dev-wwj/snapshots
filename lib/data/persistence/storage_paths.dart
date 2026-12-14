import 'package:path/path.dart' as p;

const snapshotsRootName = 'snapshots';
const recordsDirName = 'records';
const storeDbFileName = 'records.sembast.db';

String recordRelativeDir(String recordId) => p.join(recordsDirName, recordId);

String originalRelPath(String recordId) =>
    p.join(recordRelativeDir(recordId), 'original.jpg');

String cropRelPath(String recordId) =>
    p.join(recordRelativeDir(recordId), 'crop.jpg');