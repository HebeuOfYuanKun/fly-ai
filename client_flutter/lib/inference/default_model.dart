import 'tflite_engine.dart';

/// COCO 数据集 80 类标签。
///
/// 用于 YOLOv8 目标检测模型的类别标签列表。
const List<String> cocoLabels = [
    'person', 'bicycle', 'car', 'motorcycle', 'airplane', 'bus', 'train',
    'truck', 'boat', 'traffic light', 'fire hydrant', 'stop sign',
    'parking meter', 'bench', 'bird', 'cat', 'dog', 'horse', 'sheep', 'cow',
    'elephant', 'bear', 'zebra', 'giraffe', 'backpack', 'umbrella', 'handbag',
    'tie', 'suitcase', 'frisbee', 'skis', 'snowboard', 'sports ball', 'kite',
    'baseball bat', 'baseball glove', 'skateboard', 'surfboard',
    'tennis racket', 'bottle', 'wine glass', 'cup', 'fork', 'knife', 'spoon',
    'bowl', 'banana', 'apple', 'sandwich', 'orange', 'broccoli', 'carrot',
    'hot dog', 'pizza', 'donut', 'cake', 'chair', 'couch', 'potted plant',
    'bed', 'dining table', 'toilet', 'tv', 'laptop', 'mouse', 'remote',
    'keyboard', 'cell phone', 'microwave', 'oven', 'toaster', 'sink',
    'refrigerator', 'book', 'clock', 'vase', 'scissors', 'teddy bear',
    'hair drier', 'toothbrush',
];

/// 默认模型配置工具类。
///
/// 提供内嵌的 YOLOv8n 模型配置，方便应用直接使用基础模型。
class DefaultModelConfig {
    /// 内嵌的 YOLOv8n 模型路径（assets 路径）。
    static const String embeddedModelPath = 'models/yolov8n.tflite';

    /// YOLOv8n 模型的输入尺寸（640x640）。
    static const int yolov8nInputSize = 640;

    /// 获取默认的 YOLOv8n 模型配置。
    ///
    /// [confidenceThreshold] 置信度阈值，默认 0.5。
    /// [iouThreshold] IoU 阈值，默认 0.45。
    /// 返回配置好的 [ModelConfig] 实例。
    static ModelConfig getDefaultYolov8nConfig({
        double confidenceThreshold = 0.5,
        double iouThreshold = 0.45,
    }) {
        return ModelConfig(
            modelPath: embeddedModelPath,
            labels: cocoLabels,
            inputSize: yolov8nInputSize,
            confidenceThreshold: confidenceThreshold,
            iouThreshold: iouThreshold,
        );
    }
}
