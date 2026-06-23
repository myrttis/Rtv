import 'package:flutter/material.dart';

/// 电视支架组件
/// 独立模块，位于电视框架下方，不会被遮挡
/// 支持响应式：根据传入的电视宽度自动调整支架位置和尺寸
class TvStand extends StatelessWidget {
  /// 电视屏幕宽度，用于计算支架位置
  final double? tvWidth;
  
  /// 支架高度（相对于tvWidth的比例，默认8%）
  final double? heightRatio;
  
  /// 支架腿宽度（相对于tvWidth的比例，默认0.6%）
  final double? widthRatio;
  
  /// 支架腿旋转角度（相对于tvWidth的比例，默认0.4弧度）
  final double? angleRatio;

  const TvStand({
    Key? key,
    this.tvWidth,
    this.heightRatio,
    this.widthRatio,
    this.angleRatio,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 响应式计算：基于电视宽度或屏幕宽度
    final screenWidth = MediaQuery.of(context).size.width;
    final effectiveTvWidth = tvWidth ?? (screenWidth > 600 ? 700.0 : screenWidth - 80);
    
    // 计算支架参数
    final standHeight = heightRatio != null 
        ? effectiveTvWidth * heightRatio! 
        : effectiveTvWidth * 0.08;
    final standWidth = widthRatio != null 
        ? effectiveTvWidth * widthRatio! 
        : effectiveTvWidth * 0.012;
    final rotationAngle = angleRatio != null 
        ? angleRatio! 
        : effectiveTvWidth > 500 ? 0.4 : 0.3;
    
    // 支架腿位置：距离两侧各1/7电视宽度
    final leftOffset = effectiveTvWidth / 7;
    final rightOffset = effectiveTvWidth / 7;

    return SizedBox(
      height: standHeight,
      width: effectiveTvWidth,
      child: Stack(
        children: [
          // 左支架
          Positioned(
            bottom: 10,
            left: leftOffset,
            child: Transform.rotate(
              angle: rotationAngle,
              alignment: Alignment.bottomCenter,
              child: Container(
                width: standWidth,
                height: standHeight,
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 10, 10, 10),
                  borderRadius: BorderRadius.circular(standWidth / 2),
                ),
              ),
            ),
          ),
          // 右支架
          Positioned(
            bottom: 10,
            right: rightOffset,
            child: Transform.rotate(
              angle: -rotationAngle,
              alignment: Alignment.bottomCenter,
              child: Container(
                width: standWidth,
                height: standHeight,
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 12, 12, 12),
                  borderRadius: BorderRadius.circular(standWidth / 2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}