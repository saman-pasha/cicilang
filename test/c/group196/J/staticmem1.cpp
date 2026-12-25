template <class T> struct S1 { static int a = 1; };
template <class T> struct S { static int a = 1;
 static T b = 2;
 static T *p = 0;
 static const T k = 3; static const T *kp = 0; static const double d = 1.5; };
S<int> s;
template <class T> struct S3 { static const T d = 1.5; };
S3<double> s3;
