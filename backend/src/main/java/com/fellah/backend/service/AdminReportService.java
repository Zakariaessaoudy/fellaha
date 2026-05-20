package com.fellah.backend.service;

import com.fellah.backend.dto.response.admin.AdminReportListResponse;
import com.fellah.backend.dto.response.admin.AdminReportListResponse.ReportItem;
import com.fellah.backend.dto.response.admin.AdminReportListResponse.ReportStatusUpdated;
import com.fellah.backend.dto.response.admin.AdminReportListResponse.ReporterRef;
import com.fellah.backend.exception.ResourceNotFoundException;
import com.fellah.backend.model.NotificationAdmin;
import com.fellah.backend.model.enums.TypeNotifAdmin;
import com.fellah.backend.repository.NotificationAdminRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AdminReportService {

    private final NotificationAdminRepository notificationAdminRepository;

    public AdminReportListResponse listReports(int page, int size, String status, String type) {
        PageRequest pageable = PageRequest.of(
                Math.max(page - 1, 0),
                Math.min(Math.max(size, 1), 100),
                Sort.by(Sort.Direction.DESC, "dateCreation")
        );

        Page<NotificationAdmin> result = switch (normalizeStatus(status)) {
            case "OPEN" -> notificationAdminRepository.findByTypeAndLuOrderByDateCreationDesc(
                    TypeNotifAdmin.REPORT, false, pageable);
            case "RESOLVED" -> notificationAdminRepository.findByTypeAndLuOrderByDateCreationDesc(
                    TypeNotifAdmin.REPORT, true, pageable);
            default -> notificationAdminRepository.findByTypeOrderByDateCreationDesc(TypeNotifAdmin.REPORT, pageable);
        };

        List<ReportItem> items = result.getContent().stream()
                .map(this::toItem)
                .toList();

        return new AdminReportListResponse(page, pageable.getPageSize(), result.getTotalElements(),
                result.getTotalPages(), items);
    }

    public ReportItem getReport(Long id) {
        return toItem(findReport(id));
    }

    @Transactional
    public ReportStatusUpdated updateStatus(Long id, String status) {
        NotificationAdmin report = findReport(id);
        String normalized = normalizeStatus(status);
        if (!"OPEN".equals(normalized) && !"IN_REVIEW".equals(normalized) && !"RESOLVED".equals(normalized)) {
            throw new IllegalArgumentException("Invalid report status: " + status);
        }
        report.setLu("RESOLVED".equals(normalized));
        notificationAdminRepository.save(report);
        return new ReportStatusUpdated(report.getId(), normalized, LocalDateTime.now(ZoneOffset.UTC));
    }

    @Transactional
    public void deleteReport(Long id) {
        NotificationAdmin report = findReport(id);
        notificationAdminRepository.delete(report);
    }

    private NotificationAdmin findReport(Long id) {
        NotificationAdmin notification = notificationAdminRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Signalement introuvable : " + id));
        if (notification.getType() != TypeNotifAdmin.REPORT) {
            throw new ResourceNotFoundException("Signalement introuvable : " + id);
        }
        return notification;
    }

    private ReportItem toItem(NotificationAdmin report) {
        return new ReportItem(
                report.getId(),
                "PRODUCT",
                report.getRefId(),
                report.getTitre(),
                new ReporterRef(null, null),
                report.getMessage(),
                report.isLu() ? "RESOLVED" : "OPEN",
                report.getDateCreation()
        );
    }

    private String normalizeStatus(String status) {
        return status == null || status.isBlank() ? "" : status.trim().toUpperCase();
    }
}
