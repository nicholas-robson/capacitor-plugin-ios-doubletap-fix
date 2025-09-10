import Foundation
import Capacitor
import WebKit
import UIKit

@objc(DoubleTapFixPlugin)
public class DoubleTapFixPlugin: CAPPlugin {
    
    override public func load() {
        super.load()
        
        DispatchQueue.main.async {
            // Wait for webview to be ready
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.applyDoubleTapFix()
            }
        }
    }
    
    @objc func enable(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            self.applyDoubleTapFix()
            call.resolve()
        }
    }
    
    @objc func disable(_ call: CAPPluginCall) {
        call.resolve()
    }
    
    @objc func isEnabled(_ call: CAPPluginCall) {
        call.resolve(["enabled": true])
    }
    
    private func applyDoubleTapFix() {
        guard let bridge = self.bridge,
              let webView = bridge.webView as? WKWebView else {
            return
        }
        
        // 1. Disable text interaction (iOS 15+)
        disableTextInteraction(webView)
        
        // 2. Remove double-tap gesture recognizers
        removeDoubleTapGestures(webView)
        
        // 3. Configure scroll view to disable zoom
        configureScrollView(webView.scrollView)
        
        // 4. Inject prevention script
        injectPreventionScript(webView)
    }
    
    private func disableTextInteraction(_ webView: WKWebView) {
        if #available(iOS 15.0, *) {
            webView.configuration.preferences.isTextInteractionEnabled = false
        }
    }
    
    private func removeDoubleTapGestures(_ webView: WKWebView) {
        for subview in webView.scrollView.subviews {
            if let gestures = subview.gestureRecognizers {
                for recognizer in gestures {
                    if let tapRecognizer = recognizer as? UITapGestureRecognizer,
                       tapRecognizer.numberOfTapsRequired == 2 && 
                       tapRecognizer.numberOfTouchesRequired == 1 {
                        subview.removeGestureRecognizer(recognizer)
                    }
                }
            }
        }
    }
    
    private func configureScrollView(_ scrollView: UIScrollView) {
        scrollView.maximumZoomScale = 1.0
        scrollView.minimumZoomScale = 1.0
        scrollView.zoomScale = 1.0
        scrollView.bouncesZoom = false
        scrollView.isMultipleTouchEnabled = false
        scrollView.pinchGestureRecognizer?.isEnabled = false
    }
    
    private func injectPreventionScript(_ webView: WKWebView) {
        let script = """
        (function() {
            // CSS to prevent text selection and magnifier
            var css = `
                *, *::before, *::after {
                    -webkit-user-select: none !important;
                    -webkit-touch-callout: none !important;
                    -webkit-text-size-adjust: none !important;
                    user-select: none !important;
                    touch-action: manipulation !important;
                }
                
                input, textarea, [contenteditable="true"], [contenteditable] {
                    -webkit-user-select: text !important;
                    user-select: text !important;
                    -webkit-touch-callout: default !important;
                }
                
                body {
                    -webkit-touch-callout: none !important;
                    -webkit-user-select: none !important;
                    user-select: none !important;
                    touch-action: manipulation !important;
                }
            `;
            
            var style = document.createElement('style');
            style.type = 'text/css';
            style.innerHTML = css;
            document.head.appendChild(style);
            
            // Event prevention for double-tap magnifier
            var lastTouchEnd = 0;
            
            document.addEventListener('touchend', function(e) {
                var now = Date.now();
                if (now - lastTouchEnd <= 300) {
                    e.preventDefault();
                    e.stopPropagation();
                    e.stopImmediatePropagation();
                    return false;
                }
                lastTouchEnd = now;
            }, { capture: true, passive: false });
            
            document.addEventListener('selectstart', function(e) {
                if (!e.target.matches('input, textarea, [contenteditable]')) {
                    e.preventDefault();
                    return false;
                }
            }, { passive: false });
            
            document.addEventListener('contextmenu', function(e) {
                if (!e.target.matches('input, textarea, [contenteditable]')) {
                    e.preventDefault();
                    return false;
                }
            }, { passive: false });
        })();
        """
        
        webView.evaluateJavaScript(script, completionHandler: nil)
    }
}