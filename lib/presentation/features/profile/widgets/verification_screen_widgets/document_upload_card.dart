import 'package:flutter/material.dart';
import '../../../../../core/constants/Responsive_utils.dart';

class DocumentUploadcard extends StatelessWidget {
  final String title;
  final VoidCallback onUpload;
  final VoidCallback onRemove;
  final bool isUploaded;
  final bool isLocked;

  const DocumentUploadcard({
    super.key,
    required this.title,
    required this.onUpload,
    required this.onRemove,
    this.isUploaded = false,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    final isTablet = ResponsiveUtils.isTablet(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);

    return Container(
      width: double.infinity,
      height: isDesktop
          ? 140
          : isTablet
              ? 130
              : 120,
      margin: const EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(isDesktop
          ? 20
          : isTablet
              ? 18
              : 16),
      decoration: BoxDecoration(
        border: Border.all(
          color: isLocked
              ? Colors.grey
              : isUploaded
                  ? Colors.green
                  : Colors.black54,
          width: isLocked
              ? 1.5
              : isUploaded
                  ? 2
                  : 1,
        ),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.radius(
            context,
            mobile: 16,
            tablet: 18,
            desktop: 20,
          ),
        ),
        color: isLocked
            ? Colors.grey.shade50
            : isUploaded
                ? Colors.green.shade50
                : Colors.transparent,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: ResponsiveUtils.sp(context, 13),
                    color: isLocked ? Colors.grey : Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (isUploaded)
                Icon(
                  isLocked ? Icons.lock_outline : Icons.check_circle,
                  color: isLocked ? Colors.grey : Colors.green,
                  size: ResponsiveUtils.iconSize(
                    context,
                    mobile: 20,
                    tablet: 22,
                    desktop: 24,
                  ),
                ),
            ],
          ),
          Row(
            children: [
              // Upload/Change File Button
              SizedBox(
                width: isDesktop
                    ? 150
                    : isTablet
                        ? 140
                        : 130,
                height: isDesktop
                    ? 40
                    : isTablet
                        ? 38
                        : 35,
                child: ElevatedButton(
                  onPressed: isLocked ? null : onUpload,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isLocked
                        ? Colors.grey
                        : isUploaded
                            ? Colors.green
                            : const Color(0xFF4A89F0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        ResponsiveUtils.radius(
                          context,
                          mobile: 15,
                          tablet: 16,
                          desktop: 17,
                        ),
                      ),
                    ),
                    elevation: 0,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      isLocked
                          ? "Locked"
                          : isUploaded
                              ? "Change File"
                              : "Upload",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: ResponsiveUtils.sp(context, 13),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Remove Button
              if (isUploaded && !isLocked)
                SizedBox(
                  width: isDesktop
                      ? 110
                      : isTablet
                          ? 100
                          : 90,
                  height: isDesktop
                      ? 40
                      : isTablet
                          ? 38
                          : 35,
                  child: OutlinedButton(
                    onPressed: onRemove,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.radius(
                            context,
                            mobile: 15,
                            tablet: 16,
                            desktop: 17,
                          ),
                        ),
                      ),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        "Remove",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
