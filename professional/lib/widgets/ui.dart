import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class BrandHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? image;
  const BrandHeader({super.key, required this.title, required this.subtitle, this.image});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.primary, Color(0xFF14798A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Image.asset('../shared/assets/brand/logo-horizontal-transparent.png', height: 34, errorBuilder: (_, __, ___) => const SizedBox()),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, height: 1.1)),
          const SizedBox(height: 8),
          Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(.88), fontSize: 14, height: 1.45)),
        ])),
        if (image != null) ...[
          const SizedBox(width: 12),
          ClipRRect(borderRadius: BorderRadius.circular(22), child: Image.asset(image!, width: 110, height: 130, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox(width: 90, height: 110))),
        ]
      ]),
    );
  }
}

class PrimaryBtn extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  const PrimaryBtn({super.key, required this.label, this.onPressed, this.loading=false, this.icon});
  @override State<PrimaryBtn> createState() => _PrimaryBtnState();
}
class _PrimaryBtnState extends State<PrimaryBtn> with SingleTickerProviderStateMixin {
  double _scale = 1;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = .97),
      onTapCancel: () => setState(() => _scale = 1),
      onTapUp: (_) => setState(() => _scale = 1),
      child: AnimatedScale(scale: _scale, duration: const Duration(milliseconds: 120), curve: Curves.easeOut,
        child: ElevatedButton(
          onPressed: widget.loading ? null : () { HapticFeedback.lightImpact(); widget.onPressed?.call(); },
          child: widget.loading
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (widget.icon != null) ...[Icon(widget.icon, size: 18), const SizedBox(width: 8)],
                Text(widget.label),
              ]),
        ),
      ),
    );
  }
}

class SecondaryBtn extends StatelessWidget {
  final String label; final VoidCallback? onPressed; final IconData? icon;
  const SecondaryBtn({super.key, required this.label, this.onPressed, this.icon});
  @override Widget build(BuildContext context) => OutlinedButton(onPressed: onPressed, child: Row(mainAxisAlignment: MainAxisAlignment.center, children:[if(icon!=null)...[Icon(icon,size:18),const SizedBox(width:8)],Text(label)]));
}

class AppCard extends StatelessWidget {
  final Widget child; final EdgeInsets padding; final VoidCallback? onTap;
  const AppCard({super.key, required this.child, this.padding=const EdgeInsets.all(18), this.onTap});
  @override Widget build(BuildContext context) {
    final card = Card(child: Padding(padding: padding, child: child));
    if (onTap == null) return card;
    return InkWell(borderRadius: BorderRadius.circular(20), splashColor: AppColors.aqua.withOpacity(.14), highlightColor: AppColors.aqua.withOpacity(.06), onTap: onTap, child: card);
  }
}

class StatusPill extends StatelessWidget {
  final String label; final Color fg; final Color bg;
  const StatusPill(this.label,{super.key, this.fg=AppColors.primary, this.bg=AppColors.tealTint});
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color:bg,borderRadius:BorderRadius.circular(999)), child: Text(label, style: TextStyle(color:fg,fontWeight:FontWeight.w700,fontSize:12)));
}

class EmptyState extends StatelessWidget {
  final String title; final String body; final String image;
  const EmptyState({super.key, required this.title, required this.body, required this.image});
  @override Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children:[
    ClipRRect(borderRadius: BorderRadius.circular(24), child: Image.asset(image, height: 180, fit: BoxFit.cover, errorBuilder: (_,__,___)=>const SizedBox(height:120))),
    const SizedBox(height: 16),
    Text(title, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
    const SizedBox(height: 8),
    Text(body, textAlign: TextAlign.center),
  ])));
}

InputDecoration fieldDeco(String label, {String? hint, IconData? icon}) => InputDecoration(labelText: label, hintText: hint, prefixIcon: icon==null?null:Icon(icon));
