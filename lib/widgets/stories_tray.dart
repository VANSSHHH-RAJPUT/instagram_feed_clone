import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';

class StoriesTray extends StatelessWidget {
  const StoriesTray({super.key});

  static const _imgs = [
    'https://images.pexels.com/photos/415829/pexels-photo-415829.jpeg',
    'https://images.pexels.com/photos/247932/pexels-photo-247932.jpeg',
    'https://images.pexels.com/photos/196667/pexels-photo-196667.jpeg',
    'https://images.pexels.com/photos/3225517/pexels-photo-3225517.jpeg',
    'https://images.pexels.com/photos/1366919/pexels-photo-1366919.jpeg',
  ];

  static const _names = [
    'Your Story',
    'vansh.dev',
    'flutter.world',
    'travel.shots',
    'coffee.time',
    'mountain_',
    'urban.eye',
    'sky.diver',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 114,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            scrollDirection: Axis.horizontal,
            itemCount: _names.length,
            itemBuilder: (context, index) {
              final isYours = index == 0;
              final imgUrl = _imgs[index % _imgs.length];

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Glow effect behind ring
                        if (!isYours)
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.gradientMid.withOpacity(0.4),
                                  blurRadius: 14,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                        // Gradient ring
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: isYours ? null : AppTheme.igGradient,
                            color: isYours ? AppTheme.border(context) : null,
                          ),
                        ),
                        // White/dark gap between ring and avatar
                        Container(
                          width: 65,
                          height: 65,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.bg(context),
                          ),
                        ),
                        // Avatar image
                        ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: imgUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              color: AppTheme.border(context),
                            ),
                            errorWidget: (_, __, ___) => Icon(
                              Icons.person,
                              color: AppTheme.subtext(context),
                            ),
                          ),
                        ),
                        // "+" add badge for Your Story
                        if (isYours)
                          Positioned(
                            bottom: 2,
                            right: 2,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                gradient: AppTheme.igGradient,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppTheme.bg(context),
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 13,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    SizedBox(
                      width: 66,
                      child: Text(
                        _names[index],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.text(context),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Container(height: 0.5, color: AppTheme.border(context)),
      ],
    );
  }
}
