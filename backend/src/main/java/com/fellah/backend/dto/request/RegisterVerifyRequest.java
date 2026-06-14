package com.fellah.backend.dto.request;

import jakarta.validation.constraints.*;

public record RegisterVerifyRequest(
    @NotBlank @Pattern(regexp = "^\\+212[0-9]{9}$") String telephone,
    @NotBlank @Size(min = 6, max = 6)               String otpCode
) {}