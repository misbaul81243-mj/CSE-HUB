import { Router } from 'express';
import { requireAuth } from '../middleware/authMiddleware.js';
import { datastore } from '../data/datastore.js';

export const communityRouter = Router();

communityRouter.get('/posts', (req, res) => {
  const { type } = req.query;
  const posts = type
    ? datastore.state.communityPosts.filter((p) => p.type === type)
    : datastore.state.communityPosts;
  res.json({ posts });
});

communityRouter.post('/posts', requireAuth, (req, res) => {
  const {
    type = 'discussion',
    title,
    content,
    tags = [],
    lookingForRoles = [],
  } = req.body || {};

  if (!title || !content) {
    return res.status(400).json({ error: 'title and content are required.' });
  }

  const post = {
    id: `post_${Date.now()}`,
    authorName: req.user.name,
    authorBatch: req.user.batch,
    authorRole: req.user.role,
    type,
    title: title.trim(),
    content: content.trim(),
    tags: Array.isArray(tags) ? tags : [],
    lookingForRoles: Array.isArray(lookingForRoles) ? lookingForRoles : [],
    likes: 1,
    likedBy: [req.user.studentId],
    comments: [],
    createdAt: new Date().toISOString(),
  };
  datastore.state.communityPosts.unshift(post);
  datastore.persist();
  return res.status(201).json({ post });
});

communityRouter.post('/posts/:id/like', requireAuth, (req, res) => {
  const post = datastore.state.communityPosts.find(
    (p) => p.id === req.params.id
  );
  if (!post) return res.status(404).json({ error: 'Post not found.' });

  const likedBy = new Set(post.likedBy || []);
  if (likedBy.has(req.user.studentId)) {
    likedBy.delete(req.user.studentId);
    post.likes = Math.max(0, post.likes - 1);
  } else {
    likedBy.add(req.user.studentId);
    post.likes += 1;
  }
  post.likedBy = Array.from(likedBy);
  datastore.persist();
  return res.json({ post });
});

communityRouter.post('/posts/:id/comments', requireAuth, (req, res) => {
  const { content } = req.body || {};
  if (!content || !content.trim()) {
    return res.status(400).json({ error: 'content is required.' });
  }
  const post = datastore.state.communityPosts.find(
    (p) => p.id === req.params.id
  );
  if (!post) return res.status(404).json({ error: 'Post not found.' });

  const comment = {
    id: `cm_${Date.now()}`,
    authorName: req.user.name,
    authorBatch: req.user.batch,
    content: content.trim(),
    timeAgo: 'Just now',
  };
  post.comments.push(comment);
  datastore.persist();
  return res.status(201).json({ comment, post });
});
