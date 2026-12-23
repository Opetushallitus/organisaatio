import path from 'node:path';
import { fileURLToPath } from 'node:url';
import HtmlWebpackPlugin from 'html-webpack-plugin';
import CopyWebpackPlugin from 'copy-webpack-plugin';
import MinimizerPlugin from 'minimizer-webpack-plugin';

import common from './webpack.common.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

export default {
    ...common,
    mode: 'production',
    output: {
        filename: '[name].[contenthash].js',
        path: path.resolve(__dirname, 'dist'),
        clean: true,
    },
    devtool: 'source-map',
    plugins: [
        new HtmlWebpackPlugin({
            template: './scripts/html-template.html',
            publicPath: '/',
        }),
        new CopyWebpackPlugin({
            patterns: [{ from: 'public' }],
        }),
    ],
    optimization: {
        // Webpack 5.114.2's default minifier breaks the Markdown tokenizer on /jotpa.
        minimizer: [
            new MinimizerPlugin({
                minify: MinimizerPlugin.terserMinify,
                minimizerOptions: { compress: { passes: 2 } },
            }),
        ],
        splitChunks: {
            cacheGroups: {
                vendor: {
                    test: /[\\/]node_modules[\\/]/,
                    name: 'vendors',
                    chunks: 'all',
                },
            },
        },
    },
};
