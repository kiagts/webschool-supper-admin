import 'package:material_ui/material_ui.dart';
import 'package:teraschool/utility/constant.dart';
import 'package:teraschool/widget/photo_viewer.dart';

import 'html_text_widget.dart';
import 'loading_animation_widget.dart';
import 'youtube_video_player.dart';

class CustomContentWidget extends StatelessWidget {
  final double? fontSize;
  final Map data;
  final double? imageHeight;
  final double? videoHeight;
  const CustomContentWidget({super.key, required this.data, this.fontSize, this.imageHeight, this.videoHeight});

  @override
  Widget build(BuildContext context) {
    if (data['type'] == 'image') {
      return SizedBox(
        height: imageHeight,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(kBorderRadius),
          child: PhotoViewerImage(
            placeholder: (p0, p1) {
              return LoadingAnimationWidget();
            },

            imageUrl: data['content'] ?? '',
            fit: BoxFit.cover,
          ),
        ),
      );
    } else if (data['type'] == 'youtube') {
      return SizedBox(
        height: videoHeight,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: YoutubeVideoPlayerWidget(youtubeUrl: '${data['content'] ?? ''}'),
        ),
      );
    } else if (data['type'] == 'text') {
      return HtmlTextWidget(text: '${data['content'] ?? ''}', fontSize: fontSize);
    }

    return SizedBox();
  }
}
