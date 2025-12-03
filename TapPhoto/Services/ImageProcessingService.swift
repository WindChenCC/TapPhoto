import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins
import SwiftUI

class ImageProcessingService {
    private let context = CIContext()
    
    func resize(image: UIImage, to targetSize: CGSize) -> UIImage? {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
    
    func generateFilteredImage(from image: UIImage, type: FilterType) -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }
        let output = applyFilter(ciImage, type: type)
        if let cgImg = context.createCGImage(output, from: output.extent) {
            return UIImage(cgImage: cgImg)
        }
        return nil
    }
    
    // 滤镜实现
    private func applyFilter(_ input: CIImage, type: FilterType) -> CIImage {
        switch type {
        case .original:
            return input
            
        case .mono:
            // 黑白：将饱和度降为 0
            let filter = CIFilter.colorControls()
            filter.inputImage = input
            filter.saturation = 0.0
            filter.contrast = 1.1 // 稍微加点对比度让黑白更通透
            return filter.outputImage ?? input
            
        case .vintage:
            // 复古：棕褐色调 + 降低饱和度
            // 应用棕褐色
            let sepiaFilter = CIFilter.sepiaTone()
            sepiaFilter.inputImage = input
            sepiaFilter.intensity = 0.9
            
            // 降低一点对比度模拟旧照片的朦胧感
            let colorFilter = CIFilter.colorControls()
            colorFilter.inputImage = sepiaFilter.outputImage
            colorFilter.contrast = 0.9
            colorFilter.saturation = 0.8
            return colorFilter.outputImage ?? input
            
        case .fresh:
            // 清新：提高亮度、饱和度，加一点点冷色
            let colorFilter = CIFilter.colorControls()
            colorFilter.inputImage = input
            colorFilter.brightness = 0.05
            colorFilter.saturation = 1.2
            colorFilter.contrast = 1.1
            
            // 叠加轻微的冷色温
            let tempFilter = CIFilter.temperatureAndTint()
            tempFilter.inputImage = colorFilter.outputImage
            tempFilter.neutral = CIVector(x: 6500, y: 0)
            tempFilter.targetNeutral = CIVector(x: 6800, y: 0) // 轻微偏蓝白
            
            return tempFilter.outputImage ?? input
            
        case .warm:
            // 暖色调：调整色温 (降色温 = 变黄/暖)
            let filter = CIFilter.temperatureAndTint()
            filter.inputImage = input
            filter.neutral = CIVector(x: 6500, y: 0) // 标准白点
            filter.targetNeutral = CIVector(x: 3500, y: 0) // 目标白点 (数值越小越暖)
            return filter.outputImage ?? input
            
        case .cold:
            // 冷色调：调整色温 (升色温 = 变蓝/冷)
            let filter = CIFilter.temperatureAndTint()
            filter.inputImage = input
            filter.neutral = CIVector(x: 6500, y: 0)
            filter.targetNeutral = CIVector(x: 9500, y: 0) // 目标白点 (数值越大越冷)
            return filter.outputImage ?? input
        }
    }
    
    // 生成预览图
    func processPreview(image: UIImage, state: EditState) -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }
        
        // 滤镜
        let filteredImage = applyFilter(ciImage, type: state.filterType)
        
        // 基础调节
        let filter = CIFilter.colorControls()
        filter.inputImage = filteredImage
        filter.brightness = Float(state.brightness) / 200.0
        filter.contrast = 1.0 + Float(state.contrast) / 100.0
        filter.saturation = 1.0 + Float(state.saturation) / 100.0
        
        guard let output = filter.outputImage else { return nil }
        
        // 裁剪逻辑
        var finalOutput = output
        if let cropRect = state.cropRect {
            let extent = output.extent
            let w = extent.width
            let h = extent.height
            
            let rect = CGRect(
                x: cropRect.minX * w,
                y: (1 - cropRect.maxY) * h,
                width: cropRect.width * w,
                height: cropRect.height * h
            )
            
            let safeRect = rect.intersection(extent)
            if !safeRect.isNull {
                finalOutput = output.cropped(to: safeRect)
            }
        }
        
        if let cgImg = context.createCGImage(finalOutput, from: finalOutput.extent) {
            return UIImage(cgImage: cgImg)
        }
        return nil
    }
    
    
    // 最终渲染
    func renderFinalImage(baseImage: UIImage, state: EditState, textLayers: [TextLayerModel]) -> UIImage {
        // 计算旋转后的画布尺寸
        let rotationAngle = CGFloat(state.rotation * .pi / 180)
        let transform = CGAffineTransform(rotationAngle: rotationAngle)
        let originalRect = CGRect(origin: .zero, size: baseImage.size)
        let rotatedRect = originalRect.applying(transform)
        let newSize = CGSize(width: ceil(rotatedRect.width), height: ceil(rotatedRect.height))
        
        let format = UIGraphicsImageRendererFormat()
        format.scale = baseImage.scale
        let renderer = UIGraphicsImageRenderer(size: newSize, format: format)
        
        return renderer.image { ctx in
            let c = ctx.cgContext
            c.setAllowsAntialiasing(true)
            c.setShouldAntialias(true)
            
            c.saveGState()
            
            // 变换坐标系
            c.translateBy(x: newSize.width / 2, y: newSize.height / 2)
            c.rotate(by: rotationAngle)
            
            if state.isFlippedH { c.scaleBy(x: -1, y: 1) }
            if state.isFlippedV { c.scaleBy(x: 1, y: -1) }
            
            // 绘制底图
            baseImage.draw(in: CGRect(
                x: -baseImage.size.width / 2,
                y: -baseImage.size.height / 2,
                width: baseImage.size.width,
                height: baseImage.size.height
            ))
            
            // 绘制添文字图层
            let referenceWidth: CGFloat = 375.0
            let scaleFactor = baseImage.size.width / referenceWidth
            
            for layer in textLayers {
                let actualFontSize = layer.fontSize * scaleFactor * layer.scale
                
                var textFont = UIFont.systemFont(ofSize: actualFontSize, weight: .bold)
                if layer.fontName != "System",
                   let customFont = UIFont(name: layer.fontName, size: actualFontSize) {
                    textFont = customFont
                }
                
                let textAttrs: [NSAttributedString.Key: Any] = [
                    .font: textFont,
                    .foregroundColor: UIColor(layer.color).withAlphaComponent(layer.opacity)
                ]
                
                let string = layer.text as NSString
                let textSize = string.size(withAttributes: textAttrs)
                
                let drawX = (layer.position.x - 0.5) * baseImage.size.width
                let drawY = (layer.position.y - 0.5) * baseImage.size.height
                
                c.saveGState()
                c.translateBy(x: drawX, y: drawY)
                c.rotate(by: CGFloat(layer.rotation.radians))
                
                let drawRect = CGRect(
                    x: -textSize.width / 2,
                    y: -textSize.height / 2,
                    width: textSize.width,
                    height: textSize.height
                )
                string.draw(in: drawRect, withAttributes: textAttrs)
                c.restoreGState()
            }
            
            // 恢复绘图状态
            c.restoreGState()
            
            // 绘制水印
            let watermarkText = "训练营"
            let fontDescriptor = UIFont.systemFont(ofSize: 100, weight: .bold).fontDescriptor.withDesign(.rounded) ?? UIFont.systemFont(ofSize: 100, weight: .bold).fontDescriptor
            let font = UIFont(descriptor: fontDescriptor, size: 100)
            
            let attrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: UIColor.white.withAlphaComponent(0.5)
            ]
            let attrStr = NSAttributedString(string: watermarkText, attributes: attrs)
            let size = attrStr.size()
            
            let point = CGPoint(
                x: newSize.width - size.width - 40,
                y: newSize.height - size.height - 40
            )
            attrStr.draw(at: point)
        }
    }
}
