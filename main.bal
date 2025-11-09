import ballerina/graphql;
import ballerina/sql;

service graphql:Service /graphql on new graphql:Listener(5000) {

    resource function get class_list() returns ClassData[]|error {
        stream<Class, error?> class_list_stream;

        lock {
            class_list_stream = db_client->query(`SELECT * FROM class`);
        }

        ClassData[] classList = [];
        check from Class classRow in class_list_stream
            do {
                ClassData|error data = new ClassData(0, classRow);
                if !(data is error) {
                    classList.push(data);
                }
            };

        check class_list_stream.close();
        return classList;
    }

    isolated resource function get class_by_id(int class_id) returns ClassData|error? {
        if (class_id > 0) {
            return new ClassData(class_id);
        }
        return error("Invalid class ID");
    }

    remote function add_class(Class classRecord) returns ClassData|error? {
        sql:ExecutionResult res = check db_client->execute(
            `INSERT INTO class (class_name) VALUES (${classRecord.class_name});`
        );

        int|string? insert_id = res.lastInsertId;
        if !(insert_id is int) {
            return error("Unable to insert class");
        }

        return new ClassData(insert_id);
    }

    remote function update_class(Class classRecord) returns ClassData|error? {
        int id = classRecord.class_id ?: 0;
        if (id == 0) {
            return error("Invalid class ID");
        }

        sql:ExecutionResult res = check db_client->execute(
            `UPDATE class SET class_name = ${classRecord.class_name} WHERE class_id = ${id};`
        );

        if (res.affectedRowCount == sql:EXECUTION_FAILED) {
            return error("Unable to update class");
        }

        return new ClassData(id);
    }

    remote function delete_class(int class_id) returns int?|error? {
        sql:ExecutionResult res = check db_client->execute(
            `DELETE FROM class WHERE class_id = ${class_id};`
        );

        int? deleted = res.affectedRowCount;
        if (deleted <= 0) {
            return error("Unable to delete class with id: " + class_id.toString());
        }

        return deleted;
    }

    resource function get student_list() returns StudentData[]|error {
        stream<Student, error?> student_stream;

        lock {
            student_stream = db_client->query(`SELECT * FROM student`);
        }

        StudentData[] studentList = [];
        check from Student studentRow in student_stream
            do {
                StudentData|error data = new StudentData(0, studentRow);
                if !(data is error) {
                    studentList.push(data);
                }
                
            };

        check student_stream.close();
        return studentList;
    }

    isolated resource function get student_by_id(int student_id) returns StudentData|error? {
        if (student_id > 0) {
            return new StudentData(student_id);
        }
        return error("Invalid student ID");
    }

    remote function add_student(Student studentRecord) returns StudentData|error? {
        sql:ExecutionResult res = check db_client->execute(
            `INSERT INTO student (student_name, age, class_id)
            VALUES (${studentRecord.student_name}, ${studentRecord.age}, ${studentRecord.class_id});`
        );

        int|string? insert_id = res.lastInsertId;
        if !(insert_id is int) {
            return error("Unable to insert student");
        }

        return new StudentData(insert_id);
    }

    remote function update_student(Student studentRecord) returns StudentData|error? {
        int id = studentRecord.student_id ?: 0;
        if (id == 0) {
            return error("Invalid student ID");
        }

        sql:ExecutionResult res = check db_client->execute(
            `UPDATE student SET 
                student_name = ${studentRecord.student_name},
                age = ${studentRecord.age},
                class_id = ${studentRecord.class_id}
            WHERE student_id = ${id};`
        );

        if (res.affectedRowCount == sql:EXECUTION_FAILED) {
            return error("Unable to update student");
        }

        return new StudentData(id);
    }

    remote function delete_student(int student_id) returns int?|error? {
        sql:ExecutionResult res = check db_client->execute(
            `DELETE FROM student WHERE student_id = ${student_id};`
        );

        int? deleted = res.affectedRowCount;
        if (deleted <= 0) {
            return error("Unable to delete student with id: " + student_id.toString());
        }

        return deleted;
    }
}


// import ballerina/io;

// public function main() {
//     io:println("Hello, World!");
// }
