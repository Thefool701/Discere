import 'package:flutter/material.dart';
import '../models/tutor_model.dart';

class TutorItem extends StatefulWidget {
  final TutorModel tutor;
  final VoidCallback onTap;
  final double score;

  TutorItem({required this.tutor, required this.onTap, this.score = 0});

  @override
  State<TutorItem> createState() => _TutorItemState();
}

class _TutorItemState extends State<TutorItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 200),
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: _hover ? 6 : 8),
      decoration: BoxDecoration(
        color: _hover ? Colors.indigo.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: _hover ? [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0,2))] : [],
      ),
      child: InkWell(
        onTap: widget.onTap,
        onHover: (h) { setState(()=> _hover = h); },
        child: ListTile(
          leading: Hero(
            tag: 'tutor_${widget.tutor.id}',
            child: CircleAvatar(child: Text(widget.tutor.name.substring(0,1))),
          ),
          title: Text(widget.tutor.name),
          subtitle: Text('${widget.tutor.subjects.join(', ')}\nRating: ${widget.tutor.rating.toStringAsFixed(1)} • ₱${widget.tutor.pricePerHour.toStringAsFixed(0)}/hr'),
          isThreeLine: true,
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.score > 0) Text(widget.score.toStringAsFixed(0)),
              SizedBox(height: 4),
              widget.tutor.volunteer ? Icon(Icons.volunteer_activism, color: Colors.green, size: 18) : SizedBox.shrink(),
            ],
          ),
        ),
      ),
    );
  }
}
