struct A { using A::f;
 void f();
 using A::A;
 int z;
 using A::z;
 };
 namespace n { struct B { using B::q;
 using n::B::q;
 };
 }
