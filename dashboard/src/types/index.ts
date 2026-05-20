export interface AuthUser {
  id: number
  fullName: string
  email: string
  role: 'ADMIN'
  jobTitle: string
  avatarUrl: string
  permissions: string[]
}

export interface LoginRequest {
  email: string
  password: string
}

export interface LoginResponse {
  accessToken: string
  refreshToken: string
  tokenType: string
  expiresIn: number
  user: AuthUser
}

export interface AdminLoginUserPreview {
  id: number
  fullName: string
  email: string
  role: 'ADMIN'
  avatarUrl: string
}

export interface LoginApiResponse {
  accessToken: string
  refreshToken: string
  tokenType: string
  expiresIn: number
  user: AdminLoginUserPreview
}

export interface RefreshTokenRequest {
  refreshToken: string
}

export interface RefreshTokenResponse {
  accessToken: string
  refreshToken?: string
  tokenType: string
  expiresIn: number
}

export interface LogoutResponse {
  message: string
}

export interface PaginatedResponse<T> {
  page: number
  size: number
  totalElements: number
  totalPages: number
  items: T[]
}

export interface DashboardCard<T = number> {
  value: T
  changePercent?: number
  changeDirection?: 'UP' | 'DOWN'
  label?: string
  scale?: number
}

export interface DashboardOverview {
  cards: {
    registeredUsers: DashboardCard
    ordersToday: DashboardCard
    activeProducts: DashboardCard
    averageRating: DashboardCard<number>
  }
}

export interface ChartPoint {
  label: string
  value: number
}

export interface ChartSeries {
  range: string
  series: ChartPoint[]
}

export type OrderStatus = 'PENDING' | 'CONFIRMED' | 'DELIVERED' | 'CANCELLED'

export interface RecentOrder {
  id: string
  client: { id: number; name: string }
  farmer: { id: number; name: string }
  amount: number
  currency: string
  status: OrderStatus
  createdAt: string
}

export interface Notification {
  id: number
  type: 'ORDER' | 'REPORT' | 'USER'
  title: string
  message: string
  read: boolean
  createdAt: string
}

export interface NotificationsResponse {
  unreadCount: number
  items: Notification[]
}

export type UserStatus = 'ACTIVE' | 'SUSPENDED' | 'PENDING'
export type UserRole = 'CLIENT' | 'FARMER' | 'ADMIN'

export interface UserItem {
  id: number
  fullName: string
  email: string
  phone: string
  role: UserRole
  status: UserStatus
  createdAt: string
}

export interface UserDetail extends UserItem {
  address: string
  totalOrders: number
  totalSpent: number
}

export type ProductStatus = 'ACTIVE' | 'INACTIVE' | 'PENDING'

export interface ProductItem {
  id: number
  name: string
  category: string
  farmer: string
  price: number
  currency: string
  stock: number
  status: ProductStatus
  rating: number
}

export interface OrderItem {
  id: string
  client: { id: number; name: string }
  farmer: { id: number; name: string }
  amount: number
  currency: string
  status: OrderStatus
  createdAt: string
}

export interface OrderLineItem {
  productId: number
  name: string
  qty: number
  unitPrice: number
  total: number
}

export interface OrderDetail extends OrderItem {
  items: OrderLineItem[]
  subtotal: number
  deliveryFee: number
  total: number
  deliveryAddress: string
  timeline: { status: OrderStatus; at: string }[]
}

export interface OrderStats {
  totalOrders: number
  byStatus: Record<OrderStatus, number>
  totalRevenue: number
  currency: string
  averageOrderValue: number
}

export interface Category {
  id: number
  name: string
  slug: string
  productCount: number
}

export type ReportStatus = 'OPEN' | 'IN_REVIEW' | 'RESOLVED'
export type ReportType = 'PRODUCT' | 'USER' | 'ORDER'

export interface Report {
  id: number
  type: ReportType
  targetId: number
  targetName: string
  reportedBy: { id: number; name: string }
  reason: string
  status: ReportStatus
  createdAt: string
}

export interface LogEntry {
  id: number
  action: string
  performedBy: { id: number; name: string }
  targetType: string
  targetId: number
  detail: string
  ip: string
  createdAt: string
}

export interface SearchResults {
  query: string
  results: {
    users: SearchUserHit[]
    products: SearchProductHit[]
    orders: SearchOrderHit[]
  }
  totalHits: number
}

export interface SearchUserHit {
  id: number
  fullName: string
  email: string
  role: string
}

export interface SearchProductHit {
  id: number
  name: string
  category: string
  status: string
}

export interface SearchOrderHit {
  id: string
  clientName: string
  amount: number
  status: string
}

export interface MessageResponse {
  message: string
}

export interface TimestampedMutationResponse {
  id: number | string
  updatedAt: string
}

export interface DashboardRecentOrdersResponse {
  items: RecentOrder[]
  total: number
}

export interface UsersQueryParams {
  page: number
  size: number
  search?: string
  status?: UserStatus | ''
}

export interface ProductsQueryParams {
  page: number
  size: number
  search?: string
  category?: number | ''
  status?: ProductStatus | ''
}

export interface OrdersQueryParams {
  page: number
  size: number
  status?: OrderStatus | ''
  dateFrom?: string
  dateTo?: string
}

export interface ReportsQueryParams {
  page: number
  size: number
  status?: ReportStatus | ''
  type?: ReportType | ''
}

export interface LogsQueryParams {
  page: number
  size: number
  action?: string
  userId?: string
  dateFrom?: string
  dateTo?: string
}

export interface SearchQueryParams {
  q: string
}

export interface UpdateUserStatusRequest {
  status: UserStatus
  reason?: string
}

export interface ProductFormValues {
  name: string
  description: string
  categoryId: number
  farmerId: number
  price: number
  currency: string
  stock: number
  unit: string
  status: ProductStatus
}

export interface ProductMutationResponse {
  id: number
  name: string
  status?: ProductStatus
  price?: number
  createdAt?: string
  updatedAt?: string
}

export interface UpdateProductRequest {
  name: string
  price: number
  stock: number
}

export interface UpdateProductStatusRequest {
  status: ProductStatus
}

export interface UpdateOrderStatusRequest {
  status: OrderStatus
  reason?: string
}

export interface CategoryListResponse {
  items: Category[]
}

export interface CategoryFormValues {
  name: string
  slug: string
  description: string
}

export interface CategoryMutationResponse {
  id: number
  name: string
  slug?: string
  productCount?: number
  createdAt?: string
  updatedAt?: string
}

export interface UpdateReportStatusRequest {
  status: ReportStatus
  adminNote?: string
}
