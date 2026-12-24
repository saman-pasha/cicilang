struct S { int a; }; typedef int I;
void u(int i, long l, double d, int *pi, const int *pci, char *pc, const int **ppci, int **ppi, const S *pcs, const int &ri) {
  (void) const_cast<long *>(pci);
  (void) const_cast<int *>(pci);
  (void) const_cast<char *>(pi);
  (void) const_cast<int *>(i);
  (void) const_cast<int **>(ppci);
  (void) const_cast<int &>(ri);
  (void) const_cast<long &>(ri);
  (void) const_cast<int &>(5);
  (void) const_cast<S *>(pcs);
  (void) const_cast<int *>(pcs);
  (void) const_cast<const int *>(pi);
  (void) const_cast<int &&>(ri);
  (void) const_cast<volatile I *>(pi);
  (void) const_cast<int *>(nullptr);
  (void) const_cast<int *>(0);
  (void) const_cast<const int &>(d);
  (void) const_cast<void *>(pcs);
}
