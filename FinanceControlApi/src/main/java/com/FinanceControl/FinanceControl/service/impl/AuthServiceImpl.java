package com.FinanceControl.FinanceControl.service.impl;

import com.FinanceControl.FinanceControl.domain.entity.RefreshToken;
import com.FinanceControl.FinanceControl.domain.entity.UserProfile;
import com.FinanceControl.FinanceControl.domain.exception.ConflictException;
import com.FinanceControl.FinanceControl.domain.exception.UnauthorizedException;
import com.FinanceControl.FinanceControl.domain.repository.RefreshTokenRepository;
import com.FinanceControl.FinanceControl.domain.repository.UserRepository;
import com.FinanceControl.FinanceControl.dto.auth.*;
import com.FinanceControl.FinanceControl.security.JwtTokenProvider;
import com.FinanceControl.FinanceControl.service.AuthService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.time.OffsetDateTime;

@Service
@RequiredArgsConstructor
public class AuthServiceImpl implements AuthService {

    private final UserRepository userRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final JwtTokenProvider jwtTokenProvider;
    private final PasswordEncoder passwordEncoder;

    @Override
    @Transactional
    public AuthResponse register(RegisterRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new ConflictException("Email already in use");
        }

        // Validate pcts sum to 1.0 if provided
        BigDecimal needs = getOrDefault(request.getNeedsPct(), new BigDecimal("0.50"));
        BigDecimal wants = getOrDefault(request.getWantsPct(), new BigDecimal("0.30"));
        BigDecimal save = getOrDefault(request.getSavePct(), new BigDecimal("0.20"));
        BigDecimal sum = needs.add(wants).add(save);
        if (sum.compareTo(BigDecimal.ONE) != 0) {
            throw new com.FinanceControl.FinanceControl.domain.exception.BusinessException(
                "Budget percentages must sum to 1.0, got: " + sum);
        }

        UserProfile user = UserProfile.builder()
            .email(request.getEmail())
            .passwordHash(passwordEncoder.encode(request.getPassword()))
            .userName(request.getUserName())
            .monthlyIncome(getOrDefault(request.getMonthlyIncome(), BigDecimal.ZERO))
            .needsPct(needs)
            .wantsPct(wants)
            .savePct(save)
            .build();
        user = userRepository.save(user);

        String accessToken = jwtTokenProvider.generateAccessToken(user.getId(), user.getEmail());
        String refreshToken = jwtTokenProvider.generateRefreshToken(user.getId());
        saveRefreshToken(user, refreshToken);

        return toAuthResponse(user, accessToken, refreshToken);
    }

    @Override
    @Transactional
    public AuthResponse login(LoginRequest request) {
        UserProfile user = userRepository.findByEmailAndDeletedAtIsNull(request.getEmail())
            .orElseThrow(() -> new UnauthorizedException("Invalid credentials"));
        if (!passwordEncoder.matches(request.getPassword(), user.getPasswordHash())) {
            throw new UnauthorizedException("Invalid credentials");
        }

        String accessToken = jwtTokenProvider.generateAccessToken(user.getId(), user.getEmail());
        String refreshToken = jwtTokenProvider.generateRefreshToken(user.getId());
        saveRefreshToken(user, refreshToken);

        return toAuthResponse(user, accessToken, refreshToken);
    }

    @Override
    @Transactional
    public AuthResponse refresh(RefreshRequest request) {
        if (jwtTokenProvider.isAccessToken(request.getRefreshToken())) {
            throw new UnauthorizedException("Access token cannot be used as refresh token");
        }
        RefreshToken storedToken = refreshTokenRepository.findByToken(request.getRefreshToken())
            .orElseThrow(() -> new UnauthorizedException("Invalid refresh token"));
        if (storedToken.isRevoked() || storedToken.getExpiresAt().isBefore(OffsetDateTime.now())) {
            throw new UnauthorizedException("Refresh token expired or revoked");
        }

        // Rotate: revoke old, issue new
        storedToken.setRevoked(true);
        refreshTokenRepository.save(storedToken);

        UserProfile user = storedToken.getUser();
        String newAccessToken = jwtTokenProvider.generateAccessToken(user.getId(), user.getEmail());
        String newRefreshToken = jwtTokenProvider.generateRefreshToken(user.getId());
        saveRefreshToken(user, newRefreshToken);

        return toAuthResponse(user, newAccessToken, newRefreshToken);
    }

    @Override
    @Transactional
    public void logout(String accessToken, String refreshToken) {
        if (accessToken != null) {
            jwtTokenProvider.blacklistToken(accessToken);
        }
        if (refreshToken != null) {
            refreshTokenRepository.findByToken(refreshToken)
                .ifPresent(t -> { t.setRevoked(true); refreshTokenRepository.save(t); });
        }
    }

    private void saveRefreshToken(UserProfile user, String rawToken) {
        long expiryMs = jwtTokenProvider.getRefreshExpirationMs();
        RefreshToken token = RefreshToken.builder()
            .user(user)
            .token(rawToken)
            .expiresAt(OffsetDateTime.now().plusSeconds(expiryMs / 1000))
            .build();
        refreshTokenRepository.save(token);
    }

    private AuthResponse toAuthResponse(UserProfile user, String access, String refresh) {
        return AuthResponse.builder()
            .accessToken(access)
            .refreshToken(refresh)
            .userId(user.getId())
            .email(user.getEmail())
            .userName(user.getUserName())
            .monthlyIncome(user.getMonthlyIncome())
            .needsPct(user.getNeedsPct())
            .wantsPct(user.getWantsPct())
            .savePct(user.getSavePct())
            .build();
    }

    private BigDecimal getOrDefault(BigDecimal value, BigDecimal def) {
        return value != null ? value : def;
    }
}
