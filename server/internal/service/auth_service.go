package service

import (
	"context"
	"fmt"
	"time"

	"media-player/internal/model"
	"media-player/internal/repository"

	"github.com/golang-jwt/jwt/v5"
	"github.com/google/uuid"
	"golang.org/x/crypto/bcrypt"
)

type AuthService struct {
	userRepo     *repository.UserRepository
	emailService *EmailService
	jwtSecret    string
	jwtExpiry    int
}

func NewAuthService(userRepo *repository.UserRepository, emailService *EmailService, jwtSecret string, jwtExpiry int) *AuthService {
	return &AuthService{
		userRepo:     userRepo,
		emailService: emailService,
		jwtSecret:    jwtSecret,
		jwtExpiry:    jwtExpiry,
	}
}

func (s *AuthService) Register(ctx context.Context, req *model.RegisterRequest) (*model.User, error) {
	exists, err := s.userRepo.ExistsByUsername(ctx, req.Username)
	if err != nil {
		return nil, err
	}
	if exists {
		return nil, fmt.Errorf("用户名已存在")
	}

	exists, err = s.userRepo.ExistsByEmail(ctx, req.Email)
	if err != nil {
		return nil, err
	}
	if exists {
		return nil, fmt.Errorf("邮箱已被注册")
	}

	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(req.Password), bcrypt.DefaultCost)
	if err != nil {
		return nil, err
	}

	user := &model.User{
		ID:       uuid.New(),
		Username: req.Username,
		Email:    req.Email,
		Password: string(hashedPassword),
		Role:     "user",
	}

	if err := s.userRepo.Create(ctx, user); err != nil {
		return nil, err
	}

	// 发送欢迎邮件（异步，不阻塞注册流程）
	go func() {
		if err := s.emailService.SendWelcomeEmail(user.Email, user.Username); err != nil {
			fmt.Printf("发送欢迎邮件失败: %v\n", err)
		}
	}()

	user.Password = ""
	return user, nil
}
func (s *AuthService) Login(ctx context.Context, req *model.LoginRequest) (*model.LoginResponse, error) {
	user, err := s.userRepo.FindByUsername(ctx, req.Username)
	if err != nil {
		return nil, fmt.Errorf("用户名或密码错误")
	}

	if err := bcrypt.CompareHashAndPassword([]byte(user.Password), []byte(req.Password)); err != nil {
		return nil, fmt.Errorf("用户名或密码错误")
	}

	token, err := s.generateToken(user)
	if err != nil {
		return nil, err
	}

	user.Password = ""
	return &model.LoginResponse{
		AccessToken: token,
		TokenType:   "Bearer",
		ExpiresIn:   s.jwtExpiry,
		User:        user,
	}, nil
}

func (s *AuthService) generateToken(user *model.User) (string, error) {
	claims := jwt.MapClaims{
		"user_id":  user.ID.String(),
		"username": user.Username,
		"role":     user.Role,
		"exp":      time.Now().Add(time.Duration(s.jwtExpiry) * time.Second).Unix(),
		"iat":      time.Now().Unix(),
	}

	token := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
	return token.SignedString([]byte(s.jwtSecret))
}

func (s *AuthService) ValidateToken(tokenString string) (*model.User, error) {
	token, err := jwt.Parse(tokenString, func(token *jwt.Token) (interface{}, error) {
		if _, ok := token.Method.(*jwt.SigningMethodHMAC); !ok {
			return nil, fmt.Errorf("无效的签名方法")
		}
		return []byte(s.jwtSecret), nil
	})

	if err != nil {
		return nil, err
	}

	if !token.Valid {
		return nil, fmt.Errorf("无效的 token")
	}

	claims, ok := token.Claims.(jwt.MapClaims)
	if !ok {
		return nil, fmt.Errorf("无效的 claims")
	}

	userIDStr, ok := claims["user_id"].(string)
	if !ok {
		return nil, fmt.Errorf("无效的 user_id")
	}

	userID, err := uuid.Parse(userIDStr)
	if err != nil {
		return nil, err
	}

	user, err := s.userRepo.FindByID(context.Background(), userID)
	if err != nil {
		return nil, err
	}

	user.Password = ""
	return user, nil
}


func (s *AuthService) SendVerificationCode(ctx context.Context, email, codeType string) error {
	switch codeType {
	case "register":
		exists, err := s.userRepo.ExistsByEmail(ctx, email)
		if err != nil {
			return err
		}
		if exists {
			return fmt.Errorf("邮箱已被注册")
		}
	case "reset_password":
		_, err := s.userRepo.FindByEmail(ctx, email)
		if err != nil {
			return fmt.Errorf("邮箱不存在")
		}
	default:
		return fmt.Errorf("无效的验证码类型")
	}

	_, err := s.emailService.SendVerificationCode(email, codeType)
	return err
}

func (s *AuthService) ResetPassword(ctx context.Context, req *model.ResetPasswordWithCodeRequest) error {
	if err := s.emailService.VerifyCode(req.Email, req.Code, "reset_password"); err != nil {
		return err
	}

	user, err := s.userRepo.FindByEmail(ctx, req.Email)
	if err != nil {
		return fmt.Errorf("邮箱不存在")
	}

	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(req.NewPassword), bcrypt.DefaultCost)
	if err != nil {
		return err
	}

	user.Password = string(hashedPassword)
	// TODO: 实现 UpdatePassword 方法
	return fmt.Errorf("密码重置功能待实现")
}


func (s *AuthService) RegisterWithCode(ctx context.Context, req *model.RegisterWithCodeRequest) (*model.User, error) {
	if err := s.emailService.VerifyCode(req.Email, req.Code, "register"); err != nil {
		return nil, err
	}

	exists, err := s.userRepo.ExistsByUsername(ctx, req.Username)
	if err != nil {
		return nil, err
	}
	if exists {
		return nil, fmt.Errorf("用户名已存在")
	}

	exists, err = s.userRepo.ExistsByEmail(ctx, req.Email)
	if err != nil {
		return nil, err
	}
	if exists {
		return nil, fmt.Errorf("邮箱已被注册")
	}

	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(req.Password), bcrypt.DefaultCost)
	if err != nil {
		return nil, err
	}

	user := &model.User{
		ID:       uuid.New(),
		Username: req.Username,
		Email:    req.Email,
		Password: string(hashedPassword),
		Role:     "user",
	}

	if err := s.userRepo.Create(ctx, user); err != nil {
		return nil, err
	}

	// 发送欢迎邮件（异步，不阻塞注册流程）
	go func() {
		if err := s.emailService.SendWelcomeEmail(user.Email, user.Username); err != nil {
			fmt.Printf("发送欢迎邮件失败: %v\n", err)
		}
	}()

	user.Password = ""
	return user, nil
}
