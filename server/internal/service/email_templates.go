package service

import "fmt"

// 邮件模板头部
func getEmailHeader(title string) string {
	return fmt.Sprintf(`<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <style>
        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .header { background: linear-gradient(135deg, #667eea 0%s, #764ba2 100%s); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0; }
        .content { background: #f9f9f9; padding: 30px; border-radius: 0 0 10px 10px; }
        .code { background: white; border: 2px dashed #667eea; padding: 20px; text-align: center; font-size: 32px; font-weight: bold; color: #667eea; letter-spacing: 5px; margin: 20px 0; border-radius: 5px; }
        .warning { background: #fff3cd; border-left: 4px solid #ffc107; padding: 15px; margin: 20px 0; }
        .footer { text-align: center; margin-top: 20px; color: #999; font-size: 12px; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>%s</h1>
        </div>
        <div class="content">`, "%", "%", title)
}

// 邮件模板尾部
func getEmailFooter(appName string) string {
	return fmt.Sprintf(`        </div>
        <div class="footer">
            <p>此邮件由系统自动发送，请勿回复</p>
            <p>© 2025 %s. All rights reserved.</p>
        </div>
    </div>
</body>
</html>`, appName)
}

// 注册验证码邮件内容
func getRegisterEmailContent(appName, code string) string {
	header := getEmailHeader("🎬 " + appName)
	content := fmt.Sprintf(`            <p>您好，</p>
            <p>您正在进行账户验证操作，您的验证码是：</p>
            <div class="code">%s</div>
            <p><strong>验证码有效期为 10 分钟</strong>，请尽快完成验证。</p>
            <p>如果这不是您的操作，请忽略此邮件。</p>`, code)
	footer := getEmailFooter(appName)
	return header + content + footer
}

// 密码重置验证码邮件内容
func getResetPasswordEmailContent(appName, code string) string {
	header := getEmailHeader("🔐 重置密码")
	content := fmt.Sprintf(`            <p>您好，</p>
            <p>您正在重置 %s 账户密码，您的验证码是：</p>
            <div class="code">%s</div>
            <p><strong>验证码有效期为 10 分钟</strong>，请尽快完成密码重置。</p>
            <div class="warning">
                <strong>⚠️ 安全提示</strong><br>
                如果这不是您的操作，请立即登录账户修改密码，并联系我们。
            </div>`, appName, code)
	footer := getEmailFooter(appName)
	return header + content + footer
}

// 欢迎邮件内容
func getWelcomeEmailContent(appName, username string) string {
	header := getEmailHeader("🎬 欢迎加入 " + appName)
	content := fmt.Sprintf(`            <p>亲爱的 <strong>%s</strong>，</p>
            <p>欢迎加入 %s！您的账户已成功创建。</p>
            <p>现在您可以：</p>
            <ul>
                <li>📁 添加存储源（本地、WebDAV、云盘）</li>
                <li>🎬 自动扫描和识别影片</li>
                <li>🔍 智能刮削元数据</li>
                <li>📱 跨平台同步观看</li>
            </ul>
            <p>开始探索您的媒体库吧！</p>`, username, appName)
	footer := getEmailFooter(appName)
	return header + content + footer
}
