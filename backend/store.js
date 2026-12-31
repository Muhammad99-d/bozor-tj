const fs = require('fs');
const path = require('path');

const DB_PATH = path.join(__dirname, 'db.json');

const SEED_DATA = {
  users: [
    {
      id: 'u-admin',
      name: 'Admin Bozor.tj',
      phone: '+992 90 000 0000',
      password: 'admin',
      city: 'Dushanbe',
      role: 'admin',
      createdAt: '2026-01-10T08:00:00Z'
    },
    {
      id: 'u-1',
      name: 'Farhod Rahimov',
      phone: '+992 93 555 1234',
      password: '1234',
      city: 'Dushanbe',
      role: 'user',
      createdAt: '2026-02-15T10:00:00Z'
    },
    {
      id: 'u-2',
      name: 'Malika Karimova',
      phone: '+992 92 777 4321',
      password: '1234',
      city: 'Khujand',
      role: 'user',
      createdAt: '2026-03-01T12:30:00Z'
    }
  ],
  listings: [
    {
      id: 'l-1',
      title: 'Toyota Camry 2021 LE — идеальное состояние',
      description: 'Продаю Toyota Camry 2021 года, пробег 48 000 км, не бита, не крашена. Полный пакет документов, растаможена в Таджикистане. Торг у капота.',
      price: 245000,
      currency: 'TJS',
      category: 'transport',
      city: 'Dushanbe',
      condition: 'used',
      images: [
        'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?auto=format&fit=crop&w=800&q=80'
      ],
      sellerId: 'u-1',
      sellerName: 'Farhod Rahimov',
      sellerPhone: '+992 93 555 1234',
      promotion: 'vip',
      status: 'approved',
      views: 342,
      createdAt: '2026-12-30T09:15:00Z'
    },
    {
      id: 'l-2',
      title: '2-комнатная квартира, центр Душанбе (Рудаки)',
      description: 'Светлая 2-комнатная квартира 72 м² на 6 этаже новостройки. Новый ремонт, мебель, техника, лифт работает 24/7. Рядом парк Рудаки и школы.',
      price: 780000,
      currency: 'TJS',
      category: 'real_estate',
      city: 'Dushanbe',
      condition: 'new',
      images: [
        'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?auto=format&fit=crop&w=800&q=80'
      ],
      sellerId: 'u-2',
      sellerName: 'Malika Karimova',
      sellerPhone: '+992 92 777 4321',
      promotion: 'vip',
      status: 'approved',
      views: 519,
      createdAt: '2026-12-30T14:20:00Z'
    },
    {
      id: 'l-3',
      title: 'iPhone 15 Pro Max 256GB Natural Titanium',
      description: 'Оригинал, аккумулятор 98%, полный комплект с коробкой и кабелем. Использовался аккуратно в чехле.',
      price: 11200,
      currency: 'TJS',
      category: 'electronics',
      city: 'Khujand',
      condition: 'used',
      images: [
        'https://images.unsplash.com/photo-1695048133142-1a20484d2569?auto=format&fit=crop&w=800&q=80'
      ],
      sellerId: 'u-2',
      sellerName: 'Malika Karimova',
      sellerPhone: '+992 92 777 4321',
      promotion: 'top',
      status: 'approved',
      views: 215,
      createdAt: '2026-12-29T18:00:00Z'
    },
    {
      id: 'l-4',
      title: 'MacBook Air M3 16GB / 512GB Новый в упаковке',
      description: 'Абсолютно новый, запечатанный MacBook Air 13" M3. Гарантия 1 год. Доставка по Душанбе бесплатно.',
      price: 14500,
      currency: 'TJS',
      category: 'electronics',
      city: 'Dushanbe',
      condition: 'new',
      images: [
        'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?auto=format&fit=crop&w=800&q=80'
      ],
      sellerId: 'u-1',
      sellerName: 'Farhod Rahimov',
      sellerPhone: '+992 93 555 1234',
      promotion: 'top',
      status: 'approved',
      views: 178,
      createdAt: '2026-12-29T11:45:00Z'
    },
    {
      id: 'l-5',
      title: 'Современный угловой диван для гостиной',
      description: 'Удобный раскладной диван, качественная ткань, легко чистится. Производство Турция. Возможна доставка.',
      price: 6800,
      currency: 'TJS',
      category: 'home',
      city: 'Bokhtar',
      condition: 'new',
      images: [
        'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80'
      ],
      sellerId: 'u-1',
      sellerName: 'Farhod Rahimov',
      sellerPhone: '+992 93 555 1234',
      promotion: 'none',
      status: 'approved',
      views: 94,
      createdAt: '2026-12-28T16:10:00Z'
    },
    {
      id: 'l-6',
      title: 'Требуется Frontend-разработчик (React / React Native)',
      description: 'IT-компания в Душанбе ищет разработчика в офис или гибрид. Опыт от 1 года, дружная команда, официальное трудоустройство.',
      price: 9000,
      currency: 'TJS',
      category: 'jobs',
      city: 'Dushanbe',
      condition: 'new',
      images: [
        'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=800&q=80'
      ],
      sellerId: 'u-admin',
      sellerName: 'Admin Bozor.tj',
      sellerPhone: '+992 90 000 0000',
      promotion: 'none',
      status: 'approved',
      views: 263,
      createdAt: '2026-12-28T09:00:00Z'
    },
    {
      id: 'l-7',
      title: 'Ремонт квартир под ключ в Душанбе и Худжанде',
      description: 'Бригада опытных мастеров выполняет качественный ремонт квартир и офисов: электрика, сантехника, плитка, малярные работы. Гарантия.',
      price: 500,
      currency: 'TJS',
      category: 'services',
      city: 'Khujand',
      condition: 'new',
      images: [
        'https://images.unsplash.com/photo-1581578731548-c64695cc6952?auto=format&fit=crop&w=800&q=80'
      ],
      sellerId: 'u-2',
      sellerName: 'Malika Karimova',
      sellerPhone: '+992 92 777 4321',
      promotion: 'none',
      status: 'pending',
      views: 12,
      createdAt: '2026-12-31T06:00:00Z'
    }
  ],
  favorites: {
    'u-1': ['l-2', 'l-3']
  },
  messages: [
    {
      id: 'm-1',
      listingId: 'l-3',
      listingTitle: 'iPhone 15 Pro Max 256GB Natural Titanium',
      senderId: 'u-1',
      senderName: 'Farhod Rahimov',
      receiverId: 'u-2',
      receiverName: 'Malika Karimova',
      text: 'Салом! Телефон ещё в продаже? За 10 500 сомони отдадите?',
      createdAt: '2026-12-30T15:00:00Z'
    },
    {
      id: 'm-2',
      listingId: 'l-3',
      listingTitle: 'iPhone 15 Pro Max 256GB Natural Titanium',
      senderId: 'u-2',
      senderName: 'Malika Karimova',
      receiverId: 'u-1',
      receiverName: 'Farhod Rahimov',
      text: 'Ваалайкум салом! Да, в продаже. Минимум 10 800 сомони.',
      createdAt: '2026-12-30T15:05:00Z'
    }
  ]
};

function loadDb() {
  if (!fs.existsSync(DB_PATH)) {
    fs.writeFileSync(DB_PATH, JSON.stringify(SEED_DATA, null, 2), 'utf8');
    return JSON.parse(JSON.stringify(SEED_DATA));
  }
  return JSON.parse(fs.readFileSync(DB_PATH, 'utf8'));
}

function saveDb(data) {
  fs.writeFileSync(DB_PATH, JSON.stringify(data, null, 2), 'utf8');
}

module.exports = { loadDb, saveDb };
