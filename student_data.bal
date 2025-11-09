public isolated service class StudentData {
    private Student studentRecord;

    isolated function init(int? student_id = 0, Student? studentRecord = null) returns error? {
        if (studentRecord != null) {
            self.studentRecord = studentRecord.cloneReadOnly();
            return;
        }

        lock {
            Student student_raw = check db_client->queryRow(
                `SELECT * FROM student WHERE student_id = ${student_id};`
            );
            self.studentRecord = student_raw.cloneReadOnly();
        }
    }

    isolated resource function get student_id() returns int? {
        lock {
            return self.studentRecord.student_id;
        }
    }

    isolated resource function get student_name() returns string? {
        lock {
            return self.studentRecord.student_name;
        }
    }

    isolated resource function get age() returns int? {
        lock {
            return self.studentRecord.age;
        }
    }

    isolated resource function get class_id() returns int? {
        lock {
            return self.studentRecord.class_id;
        }
    }

    isolated resource function get class_details() returns ClassData|error? {
        int classId;
        lock {
            classId = self.studentRecord.class_id;
        }

        if (classId > 0) {
            return new ClassData(classId);
        }
        return error("Invalid class ID");
    }
}
