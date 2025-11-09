public isolated service class ClassData {
    private Class classRecord;

    isolated function init(int? class_id = 0, Class? classRecord = null) returns error? {
        if (classRecord != null) {
            self.classRecord = classRecord.cloneReadOnly();
            return;
        }

        lock {
            Class class_raw = check db_client->queryRow(
                `SELECT * FROM class WHERE class_id = ${class_id};`
            );
            self.classRecord = class_raw.cloneReadOnly();
        }
    }

    isolated resource function get class_id() returns int? {
        lock {
            return self.classRecord.class_id;
        }
    }

    isolated resource function get class_name() returns string? {
        lock {
            return self.classRecord.class_name;
        }
    }
}
