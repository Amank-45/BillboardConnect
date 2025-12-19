  import 'package:flutter/material.dart';


  class BillboardImageSlider extends StatefulWidget {
    final String image1;
    final String? image2;

    const BillboardImageSlider({
      Key? key,
      required this.image1,
      this.image2,
    }) : super(key: key);

    @override
    _BillboardImageSliderState createState() => _BillboardImageSliderState();
  }

  class _BillboardImageSliderState extends State<BillboardImageSlider> {
    int _currentIndex = 0;

    void _toggleImage() {
      if (widget.image2 == null) return;
      setState(() {
        _currentIndex = _currentIndex == 0 ? 1 : 0;
      });
    }

    @override
    Widget build(BuildContext context) {
      String currentImage = _currentIndex == 0 ? widget.image1 : (widget.image2 ?? widget.image1);

      return Stack(
        children: [
          Image.network(
            currentImage,
            height: 300,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                height: 300,
                color: Colors.grey[300],
                child: Center(child: Icon(Icons.broken_image, size: 50)),
              );
            },
          ),
          if (widget.image2 != null)
            Positioned(
              right: 10,
              top: 130,
              child: GestureDetector(
                onTap: _toggleImage,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    shape: BoxShape.circle,
                  ),
                  padding: EdgeInsets.all(8),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white,
                    size: 25,
                  ),
                ),
              ),
            ),
        ],
      );
    }
  }
