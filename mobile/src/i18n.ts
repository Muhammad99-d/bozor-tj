import { CategoryId, Language } from './types';

type Translations = {
  appName: string;
  tagline: string;
  tabs: {
    home: string;
    search: string;
    post: string;
    chat: string;
    profile: string;
  };
  categories: Record<CategoryId, string>;
  cities: Record<string, string>;
  searchPlaceholder: string;
  allCities: string;
  vipSection: string;
  latestSection: string;
  noListings: string;
  filters: string;
  city: string;
  condition: string;
  all: string;
  new: string;
  used: string;
  minPrice: string;
  maxPrice: string;
  apply: string;
  reset: string;
  postAdTitle: string;
  titleLabel: string;
  priceLabel: string;
  categoryLabel: string;
  descriptionLabel: string;
  photoLabel: string;
  pickPhoto: string;
  promotionLabel: string;
  promoNone: string;
  promoTop: string;
  promoVip: string;
  publishBtn: string;
  adPublished: string;
  callSeller: string;
  chatSeller: string;
  views: string;
  seller: string;
  promoteVip: string;
  messagesTitle: string;
  noMessages: string;
  typeMessage: string;
  send: string;
  profileTitle: string;
  login: string;
  register: string;
  logout: string;
  phone: string;
  password: string;
  fullName: string;
  myAds: string;
  favorites: string;
  adminPanel: string;
  language: string;
  demoAccounts: string;
  approve: string;
  reject: string;
  delete: string;
  pending: string;
  approved: string;
  rejected: string;
  stats: string;
  signInRequired: string;
};

export const I18N: Record<Language, Translations> = {
  ru: {
    appName: 'Bozor.tj',
    tagline: 'Доска объявлений Таджикистана',
    tabs: {
      home: 'Главная',
      search: 'Поиск',
      post: 'Подать',
      chat: 'Чаты',
      profile: 'Профиль',
    },
    categories: {
      all: 'Все',
      transport: 'Транспорт',
      real_estate: 'Недвижимость',
      electronics: 'Электроника',
      home: 'Для дома',
      jobs: 'Работа',
      services: 'Услуги',
    },
    cities: {
      Dushanbe: 'Душанбе',
      Khujand: 'Худжанд',
      Bokhtar: 'Бохтар',
      Kulob: 'Куляб',
      Istaravshan: 'Истаравшан',
      Tursunzoda: 'Турсунзаде',
      Khorog: 'Хорог',
      Panjakent: 'Пенджикент',
    },
    searchPlaceholder: 'Поиск машин, квартир, телефонов...',
    allCities: 'Все города',
    vipSection: 'VIP и TOP объявления',
    latestSection: 'Свежие объявления',
    noListings: 'Объявления не найдены',
    filters: 'Фильтры',
    city: 'Город',
    condition: 'Состояние',
    all: 'Любое',
    new: 'Новое',
    used: 'Б/у',
    minPrice: 'Цена от (TJS)',
    maxPrice: 'Цена до (TJS)',
    apply: 'Применить',
    reset: 'Сбросить',
    postAdTitle: 'Подать объявление',
    titleLabel: 'Заголовок',
    priceLabel: 'Цена (сомони)',
    categoryLabel: 'Категория',
    descriptionLabel: 'Описание',
    photoLabel: 'Фотография',
    pickPhoto: 'Выбрать фото',
    promotionLabel: 'Продвижение',
    promoNone: 'Обычное',
    promoTop: 'TOP (поднятие)',
    promoVip: 'VIP (вверху списка)',
    publishBtn: 'Опубликовать объявление',
    adPublished: 'Объявление успешно опубликовано!',
    callSeller: 'Позвонить',
    chatSeller: 'Написать',
    views: 'просмотров',
    seller: 'Продавец',
    promoteVip: 'Сделать VIP',
    messagesTitle: 'Сообщения',
    noMessages: 'Пока нет сообщений. Напишите продавцу из любого объявления!',
    typeMessage: 'Напишите сообщение...',
    send: 'Отпр.',
    profileTitle: 'Личный кабинет',
    login: 'Войти',
    register: 'Регистрация',
    logout: 'Выйти',
    phone: 'Телефон (+992...)',
    password: 'Пароль',
    fullName: 'Имя и фамилия',
    myAds: 'Мои объявления',
    favorites: 'Избранное',
    adminPanel: 'Админ-панель',
    language: 'Язык',
    demoAccounts: 'Демо: +992 93 555 1234 / 1234  |  Админ: +992 90 000 0000 / admin',
    approve: 'Одобрить',
    reject: 'Отклонить',
    delete: 'Удалить',
    pending: 'На проверке',
    approved: 'Активно',
    rejected: 'Отклонено',
    stats: 'Статистика площадки',
    signInRequired: 'Войдите в аккаунт, чтобы продолжить',
  },
  tj: {
    appName: 'Bozor.tj',
    tagline: 'Эълонҳои Тоҷикистон',
    tabs: {
      home: 'Асосӣ',
      search: 'Ҷустуҷӯ',
      post: 'Эълон',
      chat: 'Паёмҳо',
      profile: 'Профил',
    },
    categories: {
      all: 'Ҳама',
      transport: 'Нақлиёт',
      real_estate: 'Амволи ғайриманқул',
      electronics: 'Электроника',
      home: 'Барои хона',
      jobs: 'Кор',
      services: 'Хизматрасонӣ',
    },
    cities: {
      Dushanbe: 'Душанбе',
      Khujand: 'Хуҷанд',
      Bokhtar: 'Бохтар',
      Kulob: 'Кӯлоб',
      Istaravshan: 'Истаравшан',
      Tursunzoda: 'Турсунзода',
      Khorog: 'Хоруғ',
      Panjakent: 'Панҷакент',
    },
    searchPlaceholder: 'Ҷустуҷӯи мошин, хона, телефон...',
    allCities: 'Ҳамаи шаҳрҳо',
    vipSection: 'Эълонҳои VIP ва TOP',
    latestSection: 'Эълонҳои нав',
    noListings: 'Эълон ёфт нашуд',
    filters: 'Филтрҳо',
    city: 'Шаҳр',
    condition: 'Ҳолат',
    all: 'Ҳама',
    new: 'Нав',
    used: 'Истифодашуда',
    minPrice: 'Нарх аз (TJS)',
    maxPrice: 'Нарх то (TJS)',
    apply: 'Татбиқ',
    reset: 'Тоза кардан',
    postAdTitle: 'Ҷойгир кардани эълон',
    titleLabel: 'Сарлавҳа',
    priceLabel: 'Нарх (сомонӣ)',
    categoryLabel: 'Категория',
    descriptionLabel: 'Тавсиф',
    photoLabel: 'Акс',
    pickPhoto: 'Интихоби акс',
    promotionLabel: 'Пешбарӣ',
    promoNone: 'Оддӣ',
    promoTop: 'TOP',
    promoVip: 'VIP',
    publishBtn: 'Нашр кардани эълон',
    adPublished: 'Эълон бомуваффақият нашр шуд!',
    callSeller: 'Занг задан',
    chatSeller: 'Паём навиштан',
    views: 'дидан',
    seller: 'Фурӯшанда',
    promoteVip: 'VIP кардан',
    messagesTitle: 'Паёмҳо',
    noMessages: 'Ҳанӯз паём нест. Ба фурӯшанда нависед!',
    typeMessage: 'Паём нависед...',
    send: 'Фиристодан',
    profileTitle: 'Кабинети шахсӣ',
    login: 'Ворид шудан',
    register: 'Бақайдгирӣ',
    logout: 'Баромадан',
    phone: 'Телефон (+992...)',
    password: 'Рамз',
    fullName: 'Ному насаб',
    myAds: 'Эълонҳои ман',
    favorites: 'Дӯстдоштаҳо',
    adminPanel: 'Панели админ',
    language: 'Забон',
    demoAccounts: 'Демо: +992 93 555 1234 / 1234  |  Админ: +992 90 000 0000 / admin',
    approve: 'Тасдиқ',
    reject: 'Рад',
    delete: 'Нест кардан',
    pending: 'Дар баррасӣ',
    approved: 'Фаъол',
    rejected: 'Радшуда',
    stats: 'Омори бозор',
    signInRequired: 'Барои идома додан ворид шавед',
  },
  en: {
    appName: 'Bozor.tj',
    tagline: 'Tajikistan Classifieds Marketplace',
    tabs: {
      home: 'Home',
      search: 'Search',
      post: 'Post Ad',
      chat: 'Chat',
      profile: 'Profile',
    },
    categories: {
      all: 'All',
      transport: 'Transport',
      real_estate: 'Real Estate',
      electronics: 'Electronics',
      home: 'Home & Living',
      jobs: 'Jobs',
      services: 'Services',
    },
    cities: {
      Dushanbe: 'Dushanbe',
      Khujand: 'Khujand',
      Bokhtar: 'Bokhtar',
      Kulob: 'Kulob',
      Istaravshan: 'Istaravshan',
      Tursunzoda: 'Tursunzoda',
      Khorog: 'Khorog',
      Panjakent: 'Panjakent',
    },
    searchPlaceholder: 'Search cars, apartments, phones...',
    allCities: 'All Cities',
    vipSection: 'VIP & TOP Listings',
    latestSection: 'Latest Listings',
    noListings: 'No listings found',
    filters: 'Filters',
    city: 'City',
    condition: 'Condition',
    all: 'Any',
    new: 'New',
    used: 'Used',
    minPrice: 'Min Price (TJS)',
    maxPrice: 'Max Price (TJS)',
    apply: 'Apply',
    reset: 'Reset',
    postAdTitle: 'Post a New Ad',
    titleLabel: 'Title',
    priceLabel: 'Price (TJS)',
    categoryLabel: 'Category',
    descriptionLabel: 'Description',
    photoLabel: 'Photo',
    pickPhoto: 'Pick Photo',
    promotionLabel: 'Promotion',
    promoNone: 'Standard',
    promoTop: 'TOP Boost',
    promoVip: 'VIP Featured',
    publishBtn: 'Publish Ad',
    adPublished: 'Ad published successfully!',
    callSeller: 'Call',
    chatSeller: 'Message',
    views: 'views',
    seller: 'Seller',
    promoteVip: 'Upgrade to VIP',
    messagesTitle: 'Messages',
    noMessages: 'No messages yet. Message a seller from any listing!',
    typeMessage: 'Type a message...',
    send: 'Send',
    profileTitle: 'My Account',
    login: 'Sign In',
    register: 'Register',
    logout: 'Sign Out',
    phone: 'Phone (+992...)',
    password: 'Password',
    fullName: 'Full Name',
    myAds: 'My Ads',
    favorites: 'Favorites',
    adminPanel: 'Admin Panel',
    language: 'Language',
    demoAccounts: 'Demo: +992 93 555 1234 / 1234  |  Admin: +992 90 000 0000 / admin',
    approve: 'Approve',
    reject: 'Reject',
    delete: 'Delete',
    pending: 'Pending',
    approved: 'Approved',
    rejected: 'Rejected',
    stats: 'Marketplace Stats',
    signInRequired: 'Please sign in to continue',
  },
};
