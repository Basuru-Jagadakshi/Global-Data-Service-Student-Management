public type Class record {|
    int class_id?;
    string class_name;
|};

public type Student record {|
    int student_id?;
    string student_name;
    int age;
    int class_id;
|};