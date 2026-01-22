import 'package:flutter/material.dart';

class AppCustomCurvedEdges extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height);

    final firstControlPoint = Offset(0, size.height - 20);
    final firstEndPoint = Offset(30, size.height - 20);
    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstEndPoint.dx,
      firstEndPoint.dy,
    );
  
    path.lineTo(size.width - 30, size.height - 20);

    final secondControlPoint = Offset(size.width, size.height - 20);
    final secondEndPoint = Offset(size.width, size.height);
    path.quadraticBezierTo(
      secondControlPoint.dx,
      secondControlPoint.dy,
      secondEndPoint.dx,
      secondEndPoint.dy,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return true;
  }
}






//---------------------------
// import 'package:flutter/material.dart';

// class AppCustomCurvedEdges extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     final path = Path();
//     path.lineTo(0, size.height);

//     final firstCurve = Offset(0, size.height - 20);
//     final lastCurve = Offset(30, size.height - 20);
//     path.quadraticBezierTo(
//       firstCurve.dx,
//       firstCurve.dy,
//       lastCurve.dx,
//       lastCurve.dy,
//     );

//     final secondFirstCurve = Offset(0, size.height - 20);
//     final secondlastCurve = Offset(size.width - 30, size.height - 20);

//     path.quadraticBezierTo(
//       secondFirstCurve.dx,
//       secondFirstCurve.dy,
//       secondlastCurve.dx,
//       secondlastCurve.dy,
//     );

//     final thirdFirstCurve = Offset(size.width, size.height - 20);
//     final thirdLastCurve = Offset(size.width, size.height);
//     path.quadraticBezierTo(
//       thirdFirstCurve.dx,
//       thirdFirstCurve.dy,
//       thirdLastCurve.dx,
//       thirdLastCurve.dy,
//     );

//     path.lineTo(size.width, 0);
//     path.close();
//     return path;
//   }

//   @override
//   bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
//     return true;
//   }
// }
