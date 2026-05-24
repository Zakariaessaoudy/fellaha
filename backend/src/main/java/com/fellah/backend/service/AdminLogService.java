package com.fellah.backend.service;

import com.fellah.backend.dto.response.admin.AdminLogListResponse;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.List;

@Service
public class AdminLogService {

    public AdminLogListResponse listLogs(
            int page,
            int size,
            String action,
            Long userId,
            LocalDate dateFrom,
            LocalDate dateTo) {

        int safeSize = Math.min(Math.max(size, 1), 100);
        return new AdminLogListResponse(page, safeSize, 0, 0, List.of());
    }
}
