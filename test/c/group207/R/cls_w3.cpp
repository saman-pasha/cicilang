struct A { int operator int();
 void operator long() const;
 explicit int operator bool();
 operator char(int);
 operator short(...);
 static operator float();
 A operator A *();
 };
