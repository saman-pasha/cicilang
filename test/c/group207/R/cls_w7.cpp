struct A {};
 struct C : A { using A::operator new;
 using A::operator+;
 using A::operator int;
 using A::operator=;
 using A::zz;
 };
