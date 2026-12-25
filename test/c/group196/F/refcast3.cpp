struct B { int b[3]; }; void f() { const B x{}; long l[3]; const int c[3] = {1, 2, 3};
  const_cast<long (&)[3]>(x.b);
  const_cast<int (&)[2]>(c);
  const_cast<int (&)[3]>(l);
  const_cast<int *>(c)[0];
  const_cast<int *&>(c);
}
