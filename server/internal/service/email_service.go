package service

import (
	"crypto/rand"
	"crypto/tls"
	"fmt"
	"math/big"
	"net/smtp"
	"time"
)

type EmailService struct {
	smtpHost     string
	smtpPort     int
	smtpUsername string
	smtpPassword string
	smtpFrom     string
	appName      string
	codes        map[string]*VerificationCode // email -> code
}

type VerificationCode struct {
	Code      string
	ExpiresAt time.Time
	Type      string // register, reset_password
}

func NewEmailService(host string, port int, username, password, from, appName string) *EmailService {
	return &EmailService{
		smtpHost:     host,
		smtpPort:     port,
		smtpUsername: username,
		smtpPassword: password,
		smtpFrom:     from,
		appName:      appName,
		codes:        make(map[string]*VerificationCode),
	}
}

func (s *EmailService) SendVerificationCode(email, codeType string) (string, error) {
	code := s.generateCode()
	
	s.codes[email] = &VerificationCode{
		Code:      code,
		ExpiresAt: time.Now().Add(10 * time.Minute),
		Type:      codeType,
	}

	var subject, body string
	switch codeType {
	case "register":
		subject = fmt.Sprintf("【%s】注册验证码", s.appName)
		body = getRegisterEmailContent(s.appName, code)
	case "reset_password":
		subject = fmt.Sprintf("【%s】密码重置验证码", s.appName)
		body = getResetPasswordEmailContent(s.appName, code)
	default:
		return "", fmt.Errorf("未知的验证码类型")
	}

	if s.smtpHost == "" {
		fmt.Printf("📧 [开发模式] 验证码: %s (发送给: %s, 类型: %s)\n", code, email, codeType)
		return code, nil
	}

	return code, s.sendEmail(email, subject, body)
}

func (s *EmailService) VerifyCode(email, code, codeType string) error {
	vc, exists := s.codes[email]
	if !exists {
		return fmt.Errorf("验证码不存在或已过期")
	}

	if vc.Type != codeType {
		return fmt.Errorf("验证码类型不匹配")
	}

	if time.Now().After(vc.ExpiresAt) {
		delete(s.codes, email)
		return fmt.Errorf("验证码已过期")
	}

	if vc.Code != code {
		return fmt.Errorf("验证码错误")
	}

	delete(s.codes, email)
	return nil
}

func (s *EmailService) generateCode() string {
	n, _ := rand.Int(rand.Reader, big.NewInt(1000000))
	return fmt.Sprintf("%06d", n.Int64())
}

func (s *EmailService) SendWelcomeEmail(email, username string) error {
	subject := fmt.Sprintf("欢迎加入 %s", s.appName)
	body := getWelcomeEmailContent(s.appName, username)

	if s.smtpHost == "" {
		fmt.Printf("📧 [开发模式] 欢迎邮件 (发送给: %s, 用户名: %s)\n", email, username)
		return nil
	}

	return s.sendEmail(email, subject, body)
}

func (s *EmailService) sendEmail(to, subject, body string) error {
	if s.smtpPort == 465 {
		return s.sendEmailSSL(to, subject, body)
	}
	return s.sendEmailSTARTTLS(to, subject, body)
}

// 使用 SSL 连接（465 端口）
func (s *EmailService) sendEmailSSL(to, subject, body string) error {
	addr := fmt.Sprintf("%s:%d", s.smtpHost, s.smtpPort)
	
	tlsConfig := &tls.Config{
		ServerName: s.smtpHost,
	}
	
	conn, err := tls.Dial("tcp", addr, tlsConfig)
	if err != nil {
		return fmt.Errorf("TLS 连接失败: %v", err)
	}
	defer conn.Close()
	
	client, err := smtp.NewClient(conn, s.smtpHost)
	if err != nil {
		return fmt.Errorf("SMTP 客户端创建失败: %v", err)
	}
	defer client.Close()
	
	auth := smtp.PlainAuth("", s.smtpUsername, s.smtpPassword, s.smtpHost)
	if err = client.Auth(auth); err != nil {
		return fmt.Errorf("SMTP 认证失败: %v", err)
	}
	
	if err = client.Mail(s.smtpFrom); err != nil {
		return fmt.Errorf("设置发件人失败: %v", err)
	}
	
	if err = client.Rcpt(to); err != nil {
		return fmt.Errorf("设置收件人失败: %v", err)
	}
	
	w, err := client.Data()
	if err != nil {
		return fmt.Errorf("获取数据写入器失败: %v", err)
	}
	
	msg := fmt.Sprintf("To: %s\r\n"+
		"Subject: %s\r\n"+
		"MIME-Version: 1.0\r\n"+
		"Content-Type: text/html; charset=UTF-8\r\n"+
		"\r\n"+
		"%s\r\n", to, subject, body)
	
	_, err = w.Write([]byte(msg))
	if err != nil {
		return fmt.Errorf("写入邮件内容失败: %v", err)
	}
	
	err = w.Close()
	if err != nil {
		return fmt.Errorf("关闭数据写入器失败: %v", err)
	}
	
	return client.Quit()
}

// 使用 STARTTLS 连接（587 端口）
func (s *EmailService) sendEmailSTARTTLS(to, subject, body string) error {
	auth := smtp.PlainAuth("", s.smtpUsername, s.smtpPassword, s.smtpHost)

	msg := []byte(fmt.Sprintf("To: %s\r\n"+
		"Subject: %s\r\n"+
		"MIME-Version: 1.0\r\n"+
		"Content-Type: text/html; charset=UTF-8\r\n"+
		"\r\n"+
		"%s\r\n", to, subject, body))

	addr := fmt.Sprintf("%s:%d", s.smtpHost, s.smtpPort)
	return smtp.SendMail(addr, auth, s.smtpFrom, []string{to}, msg)
}
