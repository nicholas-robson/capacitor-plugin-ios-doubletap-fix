import Foundation
import Capacitor
import WebKit
import UIKit

@objc(DoubleTapFixPlugin)
public class DoubleTapFixPlugin: CAPPlugin {
    private var lastTapTime: TimeInterval = 0
    private var tapTimer: Timer?
    
    override public func load() {
        super.load()
        
        DispatchQueue.main.async {
           
            // Wait for webview to be ready
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.setupSimpleDebug()
            }
        }
    }
    
    @objc func enable(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            self.setupSimpleDebug()
            call.resolve()
        }
    }
    
    @objc func disable(_ call: CAPPluginCall) {
        call.resolve()
    }
    
    @objc func isEnabled(_ call: CAPPluginCall) {
        call.resolve(["enabled": true])
    }
    
    private func setupSimpleDebug() {
        guard let bridge = self.bridge,
              let webView = bridge.webView else {
            return
        }
    
        self.injectSimpleScript(webView)
    }
    
    private func injectSimpleScript(_ webView: WKWebView) {
        let script = """
        (function() {
            var tapCount = 0;
            var lastTapTime = 0;
            var holdTimer = null;
            var isSecondTap = false;
            
            document.addEventListener('touchstart', function(e) {
                var now = Date.now();
                var timeSinceLastTap = now - lastTapTime;
                
                // If quick succession (within 500ms), increment tap count
                if (timeSinceLastTap < 500) {
                    tapCount++;
                } else {
                    tapCount = 1;
                }
                
                // If this is the second tap, suppress it
                if (tapCount >= 2) {
                    isSecondTap = true;
                    
                    // SUPPRESS the magnifier
                    e.preventDefault();
                    e.stopPropagation();
                    e.stopImmediatePropagation();
                    
                    return false;
                }
                
                lastTapTime = now;
                isSecondTap = false;
                
            }, { capture: true, passive: false });
            
            document.addEventListener('touchend', function(e) {
                if (isSecondTap) {
                    e.preventDefault();
                    e.stopPropagation();
                    e.stopImmediatePropagation();
                    isSecondTap = false;
                    return false;
                }
                
                if (holdTimer) {
                    clearTimeout(holdTimer);
                    holdTimer = null;
                }
                
                setTimeout(function() {
                    tapCount = 0;
                }, 600);
                
            }, { capture: true, passive: false });
            
            document.addEventListener('touchmove', function(e) {
                if (isSecondTap) {
                    e.preventDefault();
                    e.stopPropagation();
                    return false;
                }
            }, { capture: true, passive: false });
            
        })();
        """
        
        webView.evaluateJavaScript(script, completionHandler: nil)
    }
}