@preconcurrency import AVFoundation
import CoreMedia

public enum SampleBufferDisplay {
    public static func makeImmediateDisplayBuffer(from sampleBuffer: CMSampleBuffer) -> CMSampleBuffer? {
        var copiedBuffer: CMSampleBuffer?
        let status = CMSampleBufferCreateCopy(
            allocator: kCFAllocatorDefault,
            sampleBuffer: sampleBuffer,
            sampleBufferOut: &copiedBuffer
        )
        guard status == noErr, let displayBuffer = copiedBuffer else {
            return nil
        }

        if let attachments = CMSampleBufferGetSampleAttachmentsArray(
            displayBuffer,
            createIfNecessary: true
        ), CFArrayGetCount(attachments) > 0 {
            let dictionary = unsafeBitCast(
                CFArrayGetValueAtIndex(attachments, 0),
                to: CFMutableDictionary.self
            )
            CFDictionarySetValue(
                dictionary,
                Unmanaged.passUnretained(kCMSampleAttachmentKey_DisplayImmediately).toOpaque(),
                Unmanaged.passUnretained(kCFBooleanTrue).toOpaque()
            )
        }

        return displayBuffer
    }

    @discardableResult
    public static func enqueueImmediate(
        _ sampleBuffer: CMSampleBuffer,
        on renderer: AVSampleBufferVideoRenderer
    ) -> CMSampleBuffer? {
        guard let displayBuffer = makeImmediateDisplayBuffer(from: sampleBuffer) else {
            return nil
        }
        if renderer.requiresFlushToResumeDecoding || renderer.status == .failed {
            renderer.flush()
        }
        renderer.enqueue(displayBuffer)
        return displayBuffer
    }
}
