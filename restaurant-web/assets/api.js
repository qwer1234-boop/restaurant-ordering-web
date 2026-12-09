/* 餐厅 Web 前端 · 统一接口封装 */
(function () {
  const BASE_URL = 'http://localhost:8080/api';
  const TOKEN_KEY = 'restaurantOwnerToken';
  const USER_KEY = 'restaurantOwnerUsername';

    // 读取 localStorage 中的老板 token
  function token() {
    return localStorage.getItem(TOKEN_KEY) || '';
  }

    // 读取当前登录用户名
  function username() {
    return localStorage.getItem(USER_KEY) || '';
  }

    // 保存 token 和用户名
  function setSession(t, name) {
    localStorage.setItem(TOKEN_KEY, t || '');
    localStorage.setItem(USER_KEY, name || '');
  }

    // 退出时清空本地会话
  function clearSession() {
    localStorage.removeItem(TOKEN_KEY);
    localStorage.removeItem(USER_KEY);
  }

    // 统一 fetch：拼 base URL、判断 code、抛出可读错误
  async function request(path, options) {
    const opts = Object.assign({}, options || {});
    opts.headers = Object.assign(
      { 'Content-Type': 'application/json' },
      opts.headers || {}
    );

    let res;
    try {
      res = await fetch(BASE_URL + path, opts);
    } catch (e) {
      throw new Error('无法连接后端，请确认 8080 已启动');
    }

    let body = null;
    try { body = await res.json(); } catch (e) { /* ignore */ }

    if (!res.ok || !body || body.code !== 0) {
      throw new Error((body && body.message) || ('请求失败（HTTP ' + res.status + '）'));
    }
    return body.data;
  }

    // 老板请求：自动附带 X-Owner-Token
  function ownerRequest(path, options) {
    const t = token();
    if (!t) {
      throw new Error('未登录或登录已过期');
    }
    const opts = Object.assign({}, options || {});
    opts.headers = Object.assign({}, opts.headers || {}, { 'X-Owner-Token': t });
    return request(path, opts);
  }

    // 对查询参数做 URL 编码
  function encode(value) {
    return encodeURIComponent(value == null ? '' : value);
  }

  const IMAGE_MAP = {
    '宫保鸡丁': 'gongbao-jiding.jpg',
    '红烧肉': 'hongshaorou.jpg',
    '麻婆豆腐': 'mapo-doufu.png',
    '清蒸鲈鱼': 'qingzheng-luyu.jpg',
    '凉拌黄瓜': 'liangban-huanggua.jpg',
    '口水鸡': 'koushuiji.jpg',
    '皮蛋豆腐': 'pidan-doufu.jpg',
    '扬州炒饭': 'yangzhou-chaofan.jpg',
    '手工水饺': 'shuijiao.jpg',
    '阳春面': 'yangchun-mian.jpg',
    '鲜榨橙汁': 'xianzha-chengzhi.jpg',
    '酸梅汤': 'suanmeitang.jpg',
    '柠檬茶': 'ningmeng-cha.jpg'
  };

    // 按菜名映射本地图片，缺省回退默认图
  function dishImage(name) {
    return 'assets/dishes/' + (IMAGE_MAP[name] || 'default.jpg');
  }

  const API = {
    getCategories: () => request('/categories'),
    getDishes: (categoryId, keyword) => {
      const params = [];
      if (categoryId) params.push('categoryId=' + encode(categoryId));
      if (keyword) params.push('keyword=' + encode(keyword));
      return request('/dishes' + (params.length ? '?' + params.join('&') : ''));
    },
    getDish: (id) => request('/dishes/' + encode(id)),
    getTables: () => request('/tables'),

    createOrder: (payload) => request('/orders', { method: 'POST', body: JSON.stringify(payload) }),
    getOrders: (limit) => request('/orders?limit=' + (limit || 50)),
    getOrderDetail: (orderNo) => request('/orders/' + encode(orderNo)),

    ownerLogin: (u, p) => request('/owner/login', {
      method: 'POST', body: JSON.stringify({ username: u, password: p })
    }),
    ownerRegister: (u, p) => request('/owner/register', {
      method: 'POST', body: JSON.stringify({ username: u, password: p })
    }),
    ownerChangePassword: (oldPassword, newPassword) => ownerRequest('/owner/password', {
      method: 'PUT', body: JSON.stringify({ oldPassword, newPassword })
    }),
    ownerGetOrders: (limit, status) => {
      let q = '?limit=' + (limit || 100);
      if (status) q += '&status=' + encode(status);
      return ownerRequest('/owner/orders' + q);
    },
    ownerUpdateOrderStatus: (orderNo, status) => ownerRequest('/owner/orders/' + encode(orderNo) + '/status', {
      method: 'PUT', body: JSON.stringify({ status })
    }),
    ownerGetStats: () => ownerRequest('/owner/stats'),
    ownerGetDishes: () => ownerRequest('/owner/dishes'),
    ownerSaveDish: (dish) => {
      if (dish.id) {
        return ownerRequest('/owner/dishes/' + encode(dish.id), {
          method: 'PUT', body: JSON.stringify(dish)
        });
      }
      return ownerRequest('/owner/dishes', {
        method: 'POST', body: JSON.stringify(dish)
      });
    },
    ownerSetDishStatus: (id, status) => ownerRequest('/owner/dishes/' + encode(id) + '/status', {
      method: 'PUT', body: JSON.stringify({ status })
    })
  };

  window.API = API;
  window.Session = { token, username, setSession, clearSession };
  window.dishImage = dishImage;
})();
