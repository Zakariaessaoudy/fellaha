import { delay, http, HttpResponse } from 'msw'
import type {
  AuthUser,
  Category,
  ChartSeries,
  DashboardOverview,
  LogEntry,
  Notification,
  OrderDetail,
  OrderItem,
  OrderStats,
  OrderStatus,
  ProductItem,
  ProductStatus,
  Report,
  ReportStatus,
  SearchResults,
  UserDetail,
  UserItem,
  UserStatus,
} from '../types'

const adminUser: AuthUser = {
  id: 1,
  fullName: 'Admin FELLah',
  email: 'admin@fellah.com',
  role: 'ADMIN',
  jobTitle: 'Gestion du Terroir',
  avatarUrl: 'https://i.pravatar.cc/120?img=12',
  permissions: [
    'dashboard.read',
    'users.read',
    'products.read',
    'orders.read',
    'reports.read',
    'categories.read',
    'logs.read',
  ],
}

const now = new Date('2026-05-12T09:00:00Z')

const moroccanNames = [
  'Amine Benani',
  'Sarah Mansouri',
  'Omar Tazi',
  'Laila Kadiri',
  'Youssef Ait Ali',
  'Nadia El Fassi',
  'Hicham Berrada',
  'Meryem Chraibi',
  'Karim Boutaleb',
  'Salma Idrissi',
  'Hamza Alaoui',
  'Imane Najjar',
]

const farmerNames = [
  'Ferme Souss',
  'Atlas Bio',
  'Domaine Nour',
  'Ferme Atlas',
  'Cooperative Zaytouna',
  'Terroir Rhamna',
]

const categories: Category[] = [
  { id: 1, name: 'Fruits & Legumes', slug: 'fruits-legumes', productCount: 87 },
  { id: 2, name: 'Huiles', slug: 'huiles', productCount: 34 },
  { id: 3, name: 'Miels', slug: 'miels', productCount: 22 },
  { id: 4, name: 'Cereales', slug: 'cereales', productCount: 41 },
]

const users: UserDetail[] = Array.from({ length: 48 }, (_, index) => {
  const name = moroccanNames[index % moroccanNames.length]
  const roles = ['CLIENT', 'FARMER', 'CLIENT', 'CLIENT'] as const
  const statuses = ['ACTIVE', 'PENDING', 'SUSPENDED', 'ACTIVE'] as const

  return {
    id: 101 + index,
    fullName: name,
    email: `${name.toLowerCase().replaceAll(' ', '.')}@gmail.com`,
    phone: `+2126${String(10000000 + index).padStart(8, '0')}`,
    role: roles[index % roles.length],
    status: statuses[index % statuses.length],
    address: `${12 + index} Rue des Oliviers, Marrakech`,
    totalOrders: 2 + (index % 14),
    totalSpent: 430 + index * 85,
    createdAt: new Date(now.getTime() - index * 86_400_000).toISOString(),
  }
})

const products: ProductItem[] = Array.from({ length: 42 }, (_, index) => {
  const productNames = [
    "Huile d'Argan Bio",
    'Miel de Thym',
    'Safran de Taliouine',
    'Amlou Traditionnel',
    "Olives de l'Atlas",
    'Couscous Orge',
  ]

  return {
    id: 201 + index,
    name: productNames[index % productNames.length],
    category: categories[index % categories.length].name,
    farmer: farmerNames[index % farmerNames.length],
    price: 45 + index * 7,
    currency: 'MAD',
    stock: 10 + index * 3,
    status: (['ACTIVE', 'INACTIVE', 'PENDING'] as ProductStatus[])[index % 3],
    rating: Number((4 + ((index % 10) * 0.1)).toFixed(1)),
  }
})

const orders: OrderDetail[] = Array.from({ length: 64 }, (_, index) => {
  const status = (['PENDING', 'CONFIRMED', 'DELIVERED', 'CANCELLED'] as OrderStatus[])[index % 4]
  const product = products[index % products.length]
  const qty = (index % 3) + 1
  const subtotal = product.price * qty
  const deliveryFee = 30
  const client = users[index % users.length]

  return {
    id: `FE-${8921 + index}`,
    client: { id: client.id, name: client.fullName },
    farmer: { id: 501 + (index % farmerNames.length), name: farmerNames[index % farmerNames.length] },
    amount: subtotal + deliveryFee,
    currency: 'MAD',
    status,
    createdAt: new Date(now.getTime() - index * 3_600_000).toISOString(),
    items: [
      {
        productId: product.id,
        name: product.name,
        qty,
        unitPrice: product.price,
        total: subtotal,
      },
    ],
    subtotal,
    deliveryFee,
    total: subtotal + deliveryFee,
    deliveryAddress: client.address,
    timeline: [
      { status: 'PENDING', at: new Date(now.getTime() - index * 3_600_000 - 7_200_000).toISOString() },
      { status: 'CONFIRMED', at: new Date(now.getTime() - index * 3_600_000 - 3_600_000).toISOString() },
      { status, at: new Date(now.getTime() - index * 3_600_000).toISOString() },
    ],
  }
})

const reports: Report[] = Array.from({ length: 18 }, (_, index) => ({
  id: 301 + index,
  type: (['PRODUCT', 'USER', 'ORDER'] as const)[index % 3],
  targetId: index % 3 === 0 ? products[index % products.length].id : users[index % users.length].id,
  targetName:
    index % 3 === 0
      ? products[index % products.length].name
      : index % 3 === 1
        ? users[index % users.length].fullName
        : orders[index % orders.length].id,
  reportedBy: {
    id: users[(index + 3) % users.length].id,
    name: users[(index + 3) % users.length].fullName,
  },
  reason: ['Description trompeuse', 'Retard de livraison', 'Comportement inapproprie'][index % 3],
  status: (['OPEN', 'IN_REVIEW', 'RESOLVED'] as ReportStatus[])[index % 3],
  createdAt: new Date(now.getTime() - index * 5_400_000).toISOString(),
}))

const logs: LogEntry[] = Array.from({ length: 60 }, (_, index) => ({
  id: 9001 + index,
  action: ['USER_SUSPENDED', 'PRODUCT_CREATED', 'ORDER_STATUS_UPDATED', 'REPORT_RESOLVED'][index % 4],
  performedBy: { id: 1, name: 'Admin FELLah' },
  targetType: ['USER', 'PRODUCT', 'ORDER', 'REPORT'][index % 4],
  targetId: 101 + index,
  detail: [
    'User account suspended after moderation review.',
    "Product 'Miel de Thym' created.",
    'Order status updated after farmer confirmation.',
    'Report marked as resolved by moderator.',
  ][index % 4],
  ip: `196.200.10.${10 + (index % 20)}`,
  createdAt: new Date(now.getTime() - index * 1_800_000).toISOString(),
}))

let notifications: Notification[] = [
  {
    id: 1,
    type: 'ORDER',
    title: 'Nouvelle commande',
    message: "La commande FE-8925 vient d'etre creee.",
    read: false,
    createdAt: new Date(now.getTime() - 15 * 60_000).toISOString(),
  },
  {
    id: 2,
    type: 'REPORT',
    title: 'Nouveau signalement',
    message: 'Un produit a ete signale par un utilisateur.',
    read: false,
    createdAt: new Date(now.getTime() - 35 * 60_000).toISOString(),
  },
  {
    id: 3,
    type: 'USER',
    title: 'Nouvel agriculteur',
    message: "Un compte agriculteur attend validation.",
    read: true,
    createdAt: new Date(now.getTime() - 75 * 60_000).toISOString(),
  },
]

const paginate = <T,>(items: T[], page: number, size: number) => {
  const start = (page - 1) * size
  const end = start + size
  return {
    page,
    size,
    totalElements: items.length,
    totalPages: Math.max(1, Math.ceil(items.length / size)),
    items: items.slice(start, end),
  }
}

const matchesSearch = (value: string, search: string) =>
  value.toLowerCase().includes(search.trim().toLowerCase())

const getOverview = (): DashboardOverview => ({
  cards: {
    registeredUsers: { value: users.length, changePercent: 12, changeDirection: 'UP' },
    ordersToday: { value: 89, label: "Aujourd'hui" },
    activeProducts: { value: products.filter((product) => product.status === 'ACTIVE').length },
    averageRating: { value: 4.6, scale: 5 },
  },
})

const ordersByDay = (range: string): ChartSeries => ({
  range,
  series:
    range === '30d'
      ? [
          { label: 'S1', value: 182 },
          { label: 'S2', value: 210 },
          { label: 'S3', value: 194 },
          { label: 'S4', value: 231 },
          { label: 'S5', value: 205 },
        ]
      : [
          { label: 'LUN', value: 24 },
          { label: 'MAR', value: 38 },
          { label: 'MER', value: 27 },
          { label: 'JEU', value: 49 },
          { label: 'VEN', value: 35 },
          { label: 'SAM', value: 44 },
          { label: 'DIM', value: 58 },
        ],
})

const registrationsByWeek = (range: string): ChartSeries => ({
  range,
  series: [
    { label: 'S1', value: 12 },
    { label: 'S2', value: 24 },
    { label: 'S3', value: 18 },
    { label: 'S4', value: 33 },
    { label: 'S5', value: 26 },
  ],
})

const orderStats = (): OrderStats => ({
  totalOrders: orders.length,
  byStatus: {
    PENDING: orders.filter((order) => order.status === 'PENDING').length,
    CONFIRMED: orders.filter((order) => order.status === 'CONFIRMED').length,
    DELIVERED: orders.filter((order) => order.status === 'DELIVERED').length,
    CANCELLED: orders.filter((order) => order.status === 'CANCELLED').length,
  },
  totalRevenue: orders.reduce((sum, order) => sum + order.total, 0),
  currency: 'MAD',
  averageOrderValue:
    orders.length === 0
      ? 0
      : Number((orders.reduce((sum, order) => sum + order.total, 0) / orders.length).toFixed(2)),
})

export const handlers = [
  http.post('*/api/auth/login', async ({ request }) => {
    await delay(300)
    const payload = (await request.json()) as { email: string; password: string }

    if (payload.email !== 'admin@fellah.com' || payload.password !== 'Admin@123') {
      return HttpResponse.json({ message: 'Identifiants invalides.' }, { status: 401 })
    }

    return HttpResponse.json({
      accessToken: 'mock-access-token',
      refreshToken: 'mock-refresh-token',
      tokenType: 'Bearer',
      expiresIn: 3600,
      user: adminUser,
    })
  }),

  http.post('*/api/auth/refresh', async () => {
    await delay(300)

    return HttpResponse.json({
      accessToken: 'mock-access-token-refreshed',
      refreshToken: 'mock-refresh-token-refreshed',
      tokenType: 'Bearer',
      expiresIn: 3600,
    })
  }),

  http.get('*/api/auth/me', async () => {
    await delay(300)
    return HttpResponse.json(adminUser)
  }),

  http.get('*/api/admin/dashboard/overview', async () => {
    await delay(300)
    return HttpResponse.json(getOverview())
  }),

  http.get('*/api/admin/dashboard/orders-by-day', async ({ request }) => {
    await delay(300)
    const range = new URL(request.url).searchParams.get('range') ?? '7d'
    return HttpResponse.json(ordersByDay(range))
  }),

  http.get('*/api/admin/dashboard/registrations-by-week', async ({ request }) => {
    await delay(300)
    const range = new URL(request.url).searchParams.get('range') ?? '30d'
    return HttpResponse.json(registrationsByWeek(range))
  }),

  http.get('*/api/admin/dashboard/recent-orders', async ({ request }) => {
    await delay(300)
    const limit = Number(new URL(request.url).searchParams.get('limit') ?? '10')
    const items = orders.slice(0, limit).map<OrderItem>((order) => ({
      id: order.id,
      client: order.client,
      farmer: order.farmer,
      amount: order.amount,
      currency: order.currency,
      status: order.status,
      createdAt: order.createdAt,
    }))

    return HttpResponse.json({
      items,
      total: items.length,
    })
  }),

  http.get('*/api/admin/dashboard/notifications', async () => {
    await delay(300)
    return HttpResponse.json({
      unreadCount: notifications.filter((item) => !item.read).length,
      items: notifications,
    })
  }),

  http.get('*/api/admin/users', async ({ request }) => {
    await delay(300)
    const params = new URL(request.url).searchParams
    const page = Number(params.get('page') ?? '1')
    const size = Number(params.get('size') ?? '10')
    const search = params.get('search') ?? ''
    const status = params.get('status') ?? ''

    const filtered = users.filter((user) => {
      const searchMatch =
        search.length === 0 || matchesSearch(`${user.fullName} ${user.email}`, search)
      const statusMatch = status.length === 0 || user.status === status
      return searchMatch && statusMatch
    })

    return HttpResponse.json(paginate<UserItem>(filtered, page, size))
  }),

  http.get('*/api/admin/users/:id', async ({ params }) => {
    await delay(300)
    const user = users.find((item) => item.id === Number(params.id))

    if (!user) {
      return HttpResponse.json({ message: 'User not found.' }, { status: 404 })
    }

    return HttpResponse.json(user)
  }),

  http.patch('*/api/admin/users/:id/status', async ({ params, request }) => {
    await delay(300)
    const payload = (await request.json()) as { status: UserStatus }
    const index = users.findIndex((item) => item.id === Number(params.id))

    if (index === -1) {
      return HttpResponse.json({ message: 'User not found.' }, { status: 404 })
    }

    users[index] = { ...users[index], status: payload.status }
    return HttpResponse.json({
      id: users[index].id,
      updatedAt: new Date().toISOString(),
    })
  }),

  http.delete('*/api/admin/users/:id', async ({ params }) => {
    await delay(300)
    const index = users.findIndex((item) => item.id === Number(params.id))

    if (index === -1) {
      return HttpResponse.json({ message: 'User not found.' }, { status: 404 })
    }

    users.splice(index, 1)
    return HttpResponse.json({ message: `User ${params.id} deleted successfully.` })
  }),

  http.get('*/api/admin/products', async ({ request }) => {
    await delay(300)
    const params = new URL(request.url).searchParams
    const page = Number(params.get('page') ?? '1')
    const size = Number(params.get('size') ?? '10')
    const search = params.get('search') ?? ''
    const category = params.get('category') ?? ''
    const status = params.get('status') ?? ''

    const filtered = products.filter((product) => {
      const matchesText =
        search.length === 0 || matchesSearch(`${product.name} ${product.farmer}`, search)
      const matchesCategory = category.length === 0 || product.category === category
      const matchesStatus = status.length === 0 || product.status === status
      return matchesText && matchesCategory && matchesStatus
    })

    return HttpResponse.json(paginate<ProductItem>(filtered, page, size))
  }),

  http.post('*/api/admin/products', async ({ request }) => {
    await delay(300)
    const payload = (await request.json()) as {
      name: string
      categoryId: number
      price: number
      currency: string
      stock: number
      status: ProductStatus
    }

    const category = categories.find((item) => item.id === payload.categoryId)
    const product: ProductItem = {
      id: 201 + products.length + 1,
      name: payload.name,
      category: category?.name ?? 'Divers',
      farmer: farmerNames[products.length % farmerNames.length],
      price: payload.price,
      currency: payload.currency,
      stock: payload.stock,
      status: payload.status,
      rating: 4.5,
    }

    products.unshift(product)
    return HttpResponse.json({
      id: product.id,
      name: product.name,
      status: product.status,
      createdAt: new Date().toISOString(),
    })
  }),

  http.put('*/api/admin/products/:id', async ({ params, request }) => {
    await delay(300)
    const payload = (await request.json()) as { name: string; price: number; stock: number }
    const index = products.findIndex((item) => item.id === Number(params.id))

    if (index === -1) {
      return HttpResponse.json({ message: 'Product not found.' }, { status: 404 })
    }

    products[index] = { ...products[index], ...payload }
    return HttpResponse.json({
      id: products[index].id,
      name: products[index].name,
      price: products[index].price,
      updatedAt: new Date().toISOString(),
    })
  }),

  http.patch('*/api/admin/products/:id/status', async ({ params, request }) => {
    await delay(300)
    const payload = (await request.json()) as { status: ProductStatus }
    const index = products.findIndex((item) => item.id === Number(params.id))

    if (index === -1) {
      return HttpResponse.json({ message: 'Product not found.' }, { status: 404 })
    }

    products[index] = { ...products[index], status: payload.status }
    return HttpResponse.json({
      id: products[index].id,
      status: products[index].status,
      updatedAt: new Date().toISOString(),
    })
  }),

  http.delete('*/api/admin/products/:id', async ({ params }) => {
    await delay(300)
    const index = products.findIndex((item) => item.id === Number(params.id))

    if (index === -1) {
      return HttpResponse.json({ message: 'Product not found.' }, { status: 404 })
    }

    products.splice(index, 1)
    return HttpResponse.json({ message: `Product ${params.id} deleted successfully.` })
  }),

  http.get('*/api/admin/orders', async ({ request }) => {
    await delay(300)
    const params = new URL(request.url).searchParams
    const page = Number(params.get('page') ?? '1')
    const size = Number(params.get('size') ?? '10')
    const status = params.get('status') ?? ''
    const dateFrom = params.get('dateFrom')
    const dateTo = params.get('dateTo')

    const filtered = orders.filter((order) => {
      const matchesStatus = status.length === 0 || order.status === status
      const createdAt = order.createdAt.slice(0, 10)
      const matchesFrom = !dateFrom || createdAt >= dateFrom
      const matchesTo = !dateTo || createdAt <= dateTo
      return matchesStatus && matchesFrom && matchesTo
    })

    return HttpResponse.json(
      paginate<OrderItem>(
        filtered.map((order) => ({
          id: order.id,
          client: order.client,
          farmer: order.farmer,
          amount: order.amount,
          currency: order.currency,
          status: order.status,
          createdAt: order.createdAt,
        })),
        page,
        size,
      ),
    )
  }),

  http.get('*/api/admin/orders/stats', async () => {
    await delay(300)
    return HttpResponse.json(orderStats())
  }),

  http.get('*/api/admin/orders/:id', async ({ params }) => {
    await delay(300)
    const order = orders.find((item) => item.id === String(params.id))

    if (!order) {
      return HttpResponse.json({ message: 'Order not found.' }, { status: 404 })
    }

    return HttpResponse.json(order)
  }),

  http.patch('*/api/admin/orders/:id/status', async ({ params, request }) => {
    await delay(300)
    const payload = (await request.json()) as { status: OrderStatus }
    const index = orders.findIndex((item) => item.id === String(params.id))

    if (index === -1) {
      return HttpResponse.json({ message: 'Order not found.' }, { status: 404 })
    }

    orders[index] = {
      ...orders[index],
      status: payload.status,
      timeline: [
        ...orders[index].timeline,
        {
          status: payload.status,
          at: new Date().toISOString(),
        },
      ],
    }

    return HttpResponse.json({
      id: orders[index].id,
      updatedAt: new Date().toISOString(),
    })
  }),

  http.get('*/api/admin/categories', async () => {
    await delay(300)
    return HttpResponse.json({ items: categories })
  }),

  http.post('*/api/admin/categories', async ({ request }) => {
    await delay(300)
    const payload = (await request.json()) as { name: string; slug: string }
    const category: Category = {
      id: categories.length + 1,
      name: payload.name,
      slug: payload.slug,
      productCount: 0,
    }

    categories.push(category)
    return HttpResponse.json({
      ...category,
      createdAt: new Date().toISOString(),
    })
  }),

  http.put('*/api/admin/categories/:id', async ({ params, request }) => {
    await delay(300)
    const payload = (await request.json()) as { name: string; slug: string }
    const index = categories.findIndex((item) => item.id === Number(params.id))

    if (index === -1) {
      return HttpResponse.json({ message: 'Category not found.' }, { status: 404 })
    }

    categories[index] = { ...categories[index], ...payload }
    return HttpResponse.json({
      id: categories[index].id,
      name: categories[index].name,
      slug: categories[index].slug,
      updatedAt: new Date().toISOString(),
    })
  }),

  http.delete('*/api/admin/categories/:id', async ({ params }) => {
    await delay(300)
    const index = categories.findIndex((item) => item.id === Number(params.id))

    if (index === -1) {
      return HttpResponse.json({ message: 'Category not found.' }, { status: 404 })
    }

    categories.splice(index, 1)
    return HttpResponse.json({ message: `Category ${params.id} deleted.` })
  }),

  http.get('*/api/admin/reports', async ({ request }) => {
    await delay(300)
    const params = new URL(request.url).searchParams
    const page = Number(params.get('page') ?? '1')
    const size = Number(params.get('size') ?? '10')
    const status = params.get('status') ?? ''
    const type = params.get('type') ?? ''

    const filtered = reports.filter((report) => {
      const matchesStatus = status.length === 0 || report.status === status
      const matchesType = type.length === 0 || report.type === type
      return matchesStatus && matchesType
    })

    return HttpResponse.json(paginate(filtered, page, size))
  }),

  http.patch('*/api/admin/reports/:id/status', async ({ params, request }) => {
    await delay(300)
    const payload = (await request.json()) as { status: ReportStatus }
    const index = reports.findIndex((item) => item.id === Number(params.id))

    if (index === -1) {
      return HttpResponse.json({ message: 'Report not found.' }, { status: 404 })
    }

    reports[index] = { ...reports[index], status: payload.status }
    notifications = notifications.map((item) => ({ ...item, read: item.id === 2 ? true : item.read }))

    return HttpResponse.json({
      id: reports[index].id,
      updatedAt: new Date().toISOString(),
    })
  }),

  http.get('*/api/admin/logs', async ({ request }) => {
    await delay(300)
    const params = new URL(request.url).searchParams
    const page = Number(params.get('page') ?? '1')
    const size = Number(params.get('size') ?? '10')
    const action = params.get('action') ?? ''
    const userId = params.get('userId') ?? ''
    const dateFrom = params.get('dateFrom')
    const dateTo = params.get('dateTo')

    const filtered = logs.filter((entry) => {
      const matchesAction = action.length === 0 || matchesSearch(entry.action, action)
      const matchesUser = userId.length === 0 || String(entry.performedBy.id) === userId
      const createdAt = entry.createdAt.slice(0, 10)
      const matchesFrom = !dateFrom || createdAt >= dateFrom
      const matchesTo = !dateTo || createdAt <= dateTo
      return matchesAction && matchesUser && matchesFrom && matchesTo
    })

    return HttpResponse.json(paginate(filtered, page, size))
  }),

  http.get('*/api/admin/search', async ({ request }) => {
    await delay(300)
    const query = new URL(request.url).searchParams.get('q') ?? ''
    const userMatches = users.filter((user) => matchesSearch(`${user.fullName} ${user.email}`, query)).slice(0, 5)
    const productMatches = products.filter((product) => matchesSearch(product.name, query)).slice(0, 5)
    const orderMatches = orders
      .filter((order) => matchesSearch(`${order.id} ${order.client.name}`, query))
      .slice(0, 5)
      .map<OrderItem>((order) => ({
        id: order.id,
        client: order.client,
        farmer: order.farmer,
        amount: order.amount,
        currency: order.currency,
        status: order.status,
        createdAt: order.createdAt,
      }))

    const response: SearchResults = {
      query,
      results: {
        users: userMatches,
        products: productMatches,
        orders: orderMatches,
      },
      totalHits: userMatches.length + productMatches.length + orderMatches.length,
    }

    return HttpResponse.json(response)
  }),
]
